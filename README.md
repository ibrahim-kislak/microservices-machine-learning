# Stroke Prediction Pipeline: Event-Driven Microservices Architecture

## Overview
This repository contains a robust, fully containerized microservices architecture designed for real-time medical data processing and stroke risk prediction. Built upon an event-driven paradigm, the system seamlessly integrates an asynchronous message broker, in-memory caching, a pre-trained machine learning model, full-stack observability (metrics and distributed tracing), and modular Infrastructure as Code (IaC) for Google Cloud Platform (GCP).

The architecture is strictly modular from application code down to cloud infrastructure—following a Dependency Injection (DI) mindset where isolated manager modules, Terraform modules, and Ansible roles are cleanly composed to ensure high scalability, maintainability, and fault tolerance across discrete service boundaries.

## Technologies and Frameworks
* **Language:** Python 3.10+
* **Containerization:** Docker & Docker Compose
* **Message Broker:** RabbitMQ (AMQP protocol)
* **In-Memory Datastore:** Redis
* **Machine Learning:** H2O.ai (GLM / AutoML)
* **Observability:** Prometheus, Grafana, Jaeger & OpenTelemetry (OTLP / W3C Trace Context)
* **Infrastructure as Code (IaC):** Terraform (GCP — VPC, Firewall, Compute Engine)
* **Configuration Management:** Ansible (Role-based provisioning & deployment)
* **Testing:** `pytest` & `unittest.mock`
* **Core Python Libraries:** `h2o`, `pika`, `redis`, `prometheus-client`, `opentelemetry-api`, `opentelemetry-sdk`, `opentelemetry-exporter-otlp-proto-http`

## System Architecture and Services
The system is organized around strict separation of concerns across four modular layers:

### Modular Manager Layer (`Manager/`)
Infrastructure integrations are encapsulated into reusable manager classes and injected into each microservice:
* **`RabbitMQManager` (`Manager/rabbitmq_manager.py`):** Manages persistent AMQP connections, channels, and header-aware message publishing (`DeliveryMode.Persistent`).
* **`RedisManager` (`Manager/Redis_Manager.py`):** Manages connection-pooled Redis operations (`set_value` with TTL, `get_value`, `delete_key`).
* **`PrometheusManager` (`Manager/Prometheus_Manager.py`):** Exposes `/metrics` HTTP endpoints and tracks request totals by status (`Counter`), active in-flight requests (`Gauge`), and execution latency (`Histogram`).
* **`JaegerManager` (`Manager/Jaeger_Manager.py`):** Configures OpenTelemetry OTLP HTTP tracing (`:4318/v1/traces`) and propagates W3C Trace Context across AMQP message headers (`inject_context` / `extract_context`).

### Core Microservices (`Services/`)
The pipeline consists of three primary microservices communicating over a shared Docker bridge network:

#### 1. Publisher Service (`Services/Service_Publisher.py`)
* **Function:** Acts as the entry point for patient data streams.
* **Mechanism:** Queries the Redis cache using a unique key (`stroke_prediction:{patient_id}`).
* **Routing & Tracing:** On a cache miss, sets a temporary `PROCESSING` lock in Redis (60-second TTL), injects the active OpenTelemetry trace context into the AMQP headers, and publishes the patient payload to `prediction_exchange` (Topic Exchange) with routing key `hospital.stroke.prediction`. Exposes Prometheus metrics on host port `8002`.

#### 2. Prediction Service (`Services/Prediction_Service.py`)
* **Function:** The core ML inference engine of the pipeline.
* **Mechanism:** Subscribes to `prediction_queue` bound to `hospital.*.prediction` and extracts the distributed trace context from incoming AMQP headers so publisher and inference spans appear in a single end-to-end trace in Jaeger.
* **Processing:** Converts incoming JSON payloads into a native `H2OFrame` and runs inference using a pre-loaded H2O Generalized Linear Model (`Models/GLM_1_AutoML_1_20260716_180417`).
* **Thresholding & Caching:** Applies a statistically optimized classification threshold of `0.104433` to maximize **Recall (Sensitivity)** and minimize false negatives in imbalanced medical data. Stores the `COMPLETED` prediction result in Redis with a 3600-second TTL and exposes metrics on port `8000`.

#### 3. Logging Service (`Services/Logging_Service.py`)
* **Function:** Acts as a centralized auditing node.
* **Mechanism:** Subscribes to `logging_queue` bound to the wildcard routing key `hospital.#`, capturing all traffic traversing `prediction_exchange`, writing structured logs to both `system_logs.log` and stdout, and exposing metrics on host port `8001`.

### Observability Stack
* **Prometheus (`:9090`):** Scrapes `/metrics` every 15 seconds across `prediction_service`, `logging_service`, and `publisher_service` (`prometheus.yml`).
* **Grafana (`:3000`):** Connects to Prometheus for real-time dashboards and system health visualization (backed by persistent `grafana-storage` volume).
* **Jaeger (`:16686`):** Visualizes end-to-end distributed traces across asynchronous RabbitMQ hops via OTLP (`:4318`).

### Cloud Infrastructure & Automation (`terraform/` & `ansible/`)
Extending the same modular DI principle to cloud operations on **Google Cloud Platform (GCP)**:
* **Terraform (`terraform/`):**
  * `modules/network`: Provisions a custom VPC, regional subnet, and static external IP.
  * `modules/firewall`: Injects the VPC reference to configure SSH, internal VPC, and observability UI access (`3000`, `9090`, `16686`, `15672`), keeping internal broker/cache ports (`5672`, `6379`) private.
  * `modules/compute`: Injects network outputs and firewall tags into a dedicated-Service-Account Ubuntu 22.04 GCE instance (`e2-standard-2` default for H2O + observability stack).
  * Automatically renders `ansible/inventory/hosts.ini` from the provisioned VM's IP via `terraform/templates/inventory.tftpl`.
* **Ansible (`ansible/`):**
  * Centralized configuration in `group_vars/all.yml` injected into three modular roles orchestrated by `site.yml`:
  * `roles/common`: Base packages, timezone, and swap space for ML memory safety.
  * `roles/docker`: Official Docker Engine & Compose v2 installation with JSON log rotation.
  * `roles/app_deploy`: Syncs or clones the application stack, runs `docker compose up -d --build`, and verifies Prometheus, Grafana, Jaeger, and RabbitMQ health endpoints.

## Key Achievements
* **Decoupled & Modular Architecture:** Implemented an event-driven topology backed by DI-style `Manager` classes, modular Terraform infrastructure, and role-based Ansible automation.
* **Resource Optimization:** Integrated a Redis caching layer with `PROCESSING` / `COMPLETED` state transitions to prevent redundant CPU-intensive ML inferences.
* **Full-Stack Observability:** Added real-time Prometheus metrics, Grafana visualization, and cross-service OpenTelemetry/Jaeger distributed tracing through RabbitMQ headers.
* **Medical Data Adaptation:** Configured the inference pipeline for imbalanced healthcare data by optimizing probability thresholds to prioritize patient safety over raw accuracy.
* **Automated Unit Testing:** Built isolated unit test suites (`tests/`) covering `Prediction_Service`, `RabbitMQManager`, and `RedisManager` using mocks.

## Technical Challenges & Resolutions
During the development and orchestration of this pipeline, several critical challenges were addressed:

1. **Docker Network Resolution:**
   * *Challenge:* Services failing to connect to the datastore with `Connection Refused (111)` errors due to referencing `localhost`.
   * *Resolution:* Reconfigured the `RedisManager` class and environment variables to utilize internal Docker DNS, pointing directly to the `redis` container hostname.
2. **Asynchronous Race Conditions:**
   * *Challenge:* Publisher and Consumer services crashing upon boot because the RabbitMQ broker had not fully initialized its TCP sockets.
   * *Resolution:* Implemented startup delays and health checks within the Docker Compose configuration to ensure the broker is fully ready to accept connections before dependent services boot.
3. **Data Type Mismatches in ML Inference:**
   * *Challenge:* `TypeError` exceptions (`list indices must be integers or slices, not str`) occurring when extracting probability values from H2O models.
   * *Resolution:* Bypassed unstable Pandas conversions by directly indexing the native `H2OFrame` object (`predict["p1"][0, 0]`), ensuring type safety and improving execution speed.
4. **Trace Continuity Across Asynchronous Brokers:**
   * *Challenge:* Standard HTTP tracing breaks when requests cross asynchronous AMQP message queues.
   * *Resolution:* Implemented W3C `TraceContextTextMapPropagator` in `JaegerManager` to inject trace headers on publish and extract them on consumption, preserving end-to-end spans in Jaeger.

## Future Roadmap
The architecture is designed with extensibility in mind. Upcoming iterations will focus on:

* **Grafana Loki:** Transitioning from local file/container logs to centralized, label-based log aggregation correlated with Jaeger trace IDs.
* **Model Expansion:** Deploying a multi-model architecture (incorporating frameworks such as LightGBM, CatBoost, or Neural Networks) to run concurrent inferences and establish an ensemble voting mechanism.
* **CI/CD Automation:** Adding GitHub Actions pipelines to run `pytest`, `terraform plan`, and automated Ansible deployments on push.
* **Production Hardening:** Integrating GCP Secret Manager, reverse proxy with TLS termination, and optional Kubernetes (GKE) orchestration for horizontal autoscaling.

## Usage

### 1. Local Deployment (Docker Compose)
To provision and start the entire architecture locally, execute the following command in the repository root:
```bash
docker compose up -d --build
```

Once running, the interfaces are available at:
* **Grafana:** `http://localhost:3000` (`admin` / `admin`)
* **Prometheus:** `http://localhost:9090`
* **Jaeger UI:** `http://localhost:16686`
* **RabbitMQ Management:** `http://localhost:15672` (`guest` / `guest`)

### 2. Cloud Deployment on GCP (Terraform & Ansible)
1. Fill in your GCP project and SSH placeholders in `terraform/terraform.tfvars` (`YOUR_PROJECT_ID`, `YOUR_SSH_USER`) and `ansible/group_vars/all.yml`.
2. Provision the GCP infrastructure (automatically generates `ansible/inventory/hosts.ini`):
```bash
cd terraform
terraform init
terraform plan
terraform apply
```
3. Configure the VM and deploy the containerized stack:
```bash
cd ../ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml
```

### 3. Running Unit Tests
```bash
pytest
```

```

Once running, the interfaces are available at:
* **Grafana:** `http://localhost:3000` (`admin` / `admin`)
* **Prometheus:** `http://localhost:9090`
* **Jaeger UI:** `http://localhost:16686`
* **RabbitMQ Management:** `http://localhost:15672` (`guest` / `guest`)

### 2. Cloud Deployment on GCP (Terraform & Ansible)
1. Fill in your GCP project and SSH placeholders in `terraform/terraform.tfvars` (`YOUR_PROJECT_ID`, `YOUR_SSH_USER`) and `ansible/group_vars/all.yml`.
2. Provision the GCP infrastructure (automatically generates `ansible/inventory/hosts.ini`):
```bash
cd terraform
terraform init
terraform plan
terraform apply
```
3. Configure the VM and deploy the containerized stack:
```bash
cd ../ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml
```

### 3. Running Unit Tests
```bash
pytest
```
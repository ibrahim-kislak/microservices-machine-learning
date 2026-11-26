locals {
  ssh_tag = "${var.project_prefix}-${var.environment}-ssh"
  app_tag = "${var.project_prefix}-${var.environment}-app"
}

# SSH erişimi (Ansible & yönetim için)
resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.project_prefix}-${var.environment}-allow-ssh"
  network = var.network_self_link

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = [local.ssh_tag]
}

# Gözlemlenebilirlik ve Yönetim Arayüzleri (Grafana, Prometheus, Jaeger, RabbitMQ UI)
# Not: Redis (6379) ve RabbitMQ AMQP (5672) güvenlik gereği dışarıya açılmaz.
resource "google_compute_firewall" "allow_observability" {
  name    = "${var.project_prefix}-${var.environment}-allow-observability"
  network = var.network_self_link

  allow {
    protocol = "tcp"
    ports    = var.observability_ports
  }

  source_ranges = var.allowed_ui_cidrs
  target_tags   = [local.app_tag]
}

# VPC içi dahili iletişim (çoklu node ölçekleme hazır)
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.project_prefix}-${var.environment}-allow-internal"
  network = var.network_self_link

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.subnet_cidr]
}

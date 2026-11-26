variable "project_id" {
  description = "GCP Project ID (ör: my-stroke-ml-project)"
  type        = string
  default     = "YOUR_PROJECT_ID"
}

variable "credentials_file" {
  description = "GCP Service Account JSON anahtar dosyasının yolu (boş bırakılırsa Application Default Credentials kullanılır)"
  type        = string
  default     = ""
}

variable "region" {
  description = "GCP bölgesi (region)"
  type        = string
  default     = "europe-west3"
}

variable "zone" {
  description = "GCP alanı (zone)"
  type        = string
  default     = "europe-west3-a"
}

variable "environment" {
  description = "Ortam adı (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_prefix" {
  description = "Tüm GCP kaynakları için ortak isim öneki"
  type        = string
  default     = "stroke-ml"
}

variable "subnet_cidr" {
  description = "Özel VPC alt ağı için CIDR aralığı"
  type        = string
  default     = "10.10.0.0/24"
}

variable "machine_type" {
  description = "GCE VM makine tipi (H2O JVM + 8 konteyner için en az e2-standard-2 önerilir)"
  type        = string
  default     = "e2-standard-2"
}

variable "boot_disk_size_gb" {
  description = "VM boot disk boyutu (GB)"
  type        = number
  default     = 30
}

variable "boot_disk_image" {
  description = "VM işletim sistemi imajı"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "ssh_user" {
  description = "VM'e SSH ile bağlanılacak kullanıcı adı"
  type        = string
  default     = "YOUR_SSH_USER"
}

variable "ssh_public_key_path" {
  description = "VM metadata'ya enjekte edilecek SSH public key dosyası"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_private_key_path" {
  description = "Ansible inventory çıktısına yazılacak SSH private key dosyası"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "allowed_ssh_cidrs" {
  description = "SSH (22) portuna izin verilen CIDR blokları (güvenlik için kendi IP adresinizle sınırlandırın)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_ui_cidrs" {
  description = "Grafana, Prometheus, Jaeger ve RabbitMQ arayüzlerine izin verilen CIDR blokları"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "observability_ports" {
  description = "Dışarıya açılacak yönetim ve gözlemlenebilirlik portları (Grafana:3000, Prometheus:9090, Jaeger:16686, RabbitMQ UI:15672)"
  type        = list(string)
  default     = ["3000", "9090", "16686", "15672"]
}

variable "project_prefix" {
  description = "Kaynak isimlendirme öneki"
  type        = string
}

variable "environment" {
  description = "Ortam adı"
  type        = string
}

variable "zone" {
  description = "VM'in oluşturulacağı GCP zone"
  type        = string
}

variable "machine_type" {
  description = "GCE makine tipi"
  type        = string
}

variable "boot_disk_size_gb" {
  description = "Boot disk boyutu (GB)"
  type        = number
}

variable "boot_disk_image" {
  description = "VM işletim sistemi imajı"
  type        = string
}

variable "subnet_self_link" {
  description = "VM'in bağlanacağı subnet self_link (network modülünden enjekte edilir)"
  type        = string
}

variable "static_ip" {
  description = "VM'e atanacak statik dış IP (network modülünden enjekte edilir)"
  type        = string
}

variable "network_tags" {
  description = "VM'e atanacak firewall tag listesi (firewall modülünden enjekte edilir)"
  type        = list(string)
}

variable "ssh_user" {
  description = "SSH kullanıcı adı"
  type        = string
}

variable "ssh_public_key_path" {
  description = "SSH public key dosyasının yerel yolu"
  type        = string
}

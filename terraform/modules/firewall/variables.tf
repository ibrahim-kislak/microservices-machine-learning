variable "project_prefix" {
  description = "Kaynak isimlendirme öneki"
  type        = string
}

variable "environment" {
  description = "Ortam adı"
  type        = string
}

variable "network_self_link" {
  description = "Bağlanılacak VPC self_link (network modülünden enjekte edilir)"
  type        = string
}

variable "subnet_cidr" {
  description = "VPC içi dahili trafik için subnet CIDR"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "SSH erişimine izin verilen kaynak IP blokları"
  type        = list(string)
}

variable "allowed_ui_cidrs" {
  description = "Observability ve yönetim arayüzlerine izin verilen kaynak IP blokları"
  type        = list(string)
}

variable "observability_ports" {
  description = "Açılacak arayüz portları"
  type        = list(string)
}

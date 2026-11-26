variable "project_prefix" {
  description = "Kaynak isimlendirme öneki"
  type        = string
}

variable "environment" {
  description = "Ortam adı (dev, staging, prod)"
  type        = string
}

variable "region" {
  description = "VPC subnet ve statik IP bölgesi"
  type        = string
}

variable "subnet_cidr" {
  description = "Alt ağ CIDR bloğu"
  type        = string
}

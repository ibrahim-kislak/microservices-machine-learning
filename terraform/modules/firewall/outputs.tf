output "ssh_tag" {
  description = "SSH firewall kuralına bağlı network tag"
  value       = local.ssh_tag
}

output "app_tag" {
  description = "Uygulama ve gözlemlenebilirlik firewall kuralına bağlı network tag"
  value       = local.app_tag
}

output "all_tags" {
  description = "VM'e enjekte edilecek tüm network tag listesi"
  value       = [local.ssh_tag, local.app_tag]
}

output "vm_name" {
  description = "Oluşturulan GCE VM adı"
  value       = module.compute.instance_name
}

output "vm_external_ip" {
  description = "VM statik dış IP adresi"
  value       = module.compute.external_ip
}

output "vm_internal_ip" {
  description = "VM dahili VPC IP adresi"
  value       = module.compute.internal_ip
}

output "ssh_command" {
  description = "VM'e bağlanmak için SSH komutu"
  value       = "ssh -i ${var.ssh_private_key_path} ${var.ssh_user}@${module.compute.external_ip}"
}

output "service_urls" {
  description = "Deploy sonrası erişilebilir servis arayüzleri"
  value = {
    grafana    = "http://${module.compute.external_ip}:3000"
    prometheus = "http://${module.compute.external_ip}:9090"
    jaeger     = "http://${module.compute.external_ip}:16686"
    rabbitmq   = "http://${module.compute.external_ip}:15672"
  }
}

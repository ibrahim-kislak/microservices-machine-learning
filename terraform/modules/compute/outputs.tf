output "instance_id" {
  description = "GCE VM instance ID"
  value       = google_compute_instance.app_vm.instance_id
}

output "instance_name" {
  description = "GCE VM adı"
  value       = google_compute_instance.app_vm.name
}

output "external_ip" {
  description = "VM statik dış IP adresi"
  value       = google_compute_instance.app_vm.network_interface[0].access_config[0].nat_ip
}

output "internal_ip" {
  description = "VM VPC iç IP adresi"
  value       = google_compute_instance.app_vm.network_interface[0].network_ip
}

output "service_account_email" {
  description = "VM'e atanan özel Service Account e-posta adresi"
  value       = google_service_account.vm_sa.email
}

output "network_id" {
  description = "Oluşturulan VPC ID'si"
  value       = google_compute_network.vpc.id
}

output "network_name" {
  description = "Oluşturulan VPC adı"
  value       = google_compute_network.vpc.name
}

output "network_self_link" {
  description = "Oluşturulan VPC self_link değeri"
  value       = google_compute_network.vpc.self_link
}

output "subnet_id" {
  description = "Oluşturulan Subnet ID'si"
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_self_link" {
  description = "Oluşturulan Subnet self_link değeri"
  value       = google_compute_subnetwork.subnet.self_link
}

output "static_ip" {
  description = "Ayrılan statik dış IP adresi"
  value       = google_compute_address.static_ip.address
}

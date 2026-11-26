# =============================================================================
# Modüler GCP Altyapı Orkestrasyonu (Dependency Injection Mantığı)
# Her modül tek bir sorumluluğu üstlenir; bağımlılıklar output -> input olarak enjekte edilir.
# =============================================================================

# 1. Ağ Katmanı (VPC, Subnet, Static External IP)
module "network" {
  source = "./modules/network"

  project_prefix = var.project_prefix
  environment    = var.environment
  region         = var.region
  subnet_cidr    = var.subnet_cidr
}

# 2. Güvenlik Duvarı Katmanı (network modülünün çıktıları enjekte edilir)
module "firewall" {
  source = "./modules/firewall"

  project_prefix      = var.project_prefix
  environment         = var.environment
  network_self_link   = module.network.network_self_link
  subnet_cidr         = var.subnet_cidr
  allowed_ssh_cidrs   = var.allowed_ssh_cidrs
  allowed_ui_cidrs    = var.allowed_ui_cidrs
  observability_ports = var.observability_ports
}

# 3. Hesaplama Katmanı (network ve firewall modüllerinin çıktıları enjekte edilir)
module "compute" {
  source = "./modules/compute"

  project_prefix      = var.project_prefix
  environment         = var.environment
  zone                = var.zone
  machine_type        = var.machine_type
  boot_disk_size_gb   = var.boot_disk_size_gb
  boot_disk_image     = var.boot_disk_image
  subnet_self_link    = module.network.subnet_self_link
  static_ip           = module.network.static_ip
  network_tags        = module.firewall.all_tags
  ssh_user            = var.ssh_user
  ssh_public_key_path = var.ssh_public_key_path
}

# 4. Ansible Inventory Entegrasyonu (VM IP'sini otomatik olarak Ansible'a aktarır)
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory/hosts.ini"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.tftpl", {
    vm_name              = module.compute.instance_name
    vm_ip                = module.compute.external_ip
    ssh_user             = var.ssh_user
    ssh_private_key_path = var.ssh_private_key_path
    gcp_project_id       = var.project_id
    gcp_zone             = var.zone
  })
}

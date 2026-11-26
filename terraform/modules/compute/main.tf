# VM için ayrılmış özel Service Account (default compute SA yerine)
resource "google_service_account" "vm_sa" {
  account_id   = "${var.project_prefix}-${var.environment}-sa"
  display_name = "${var.project_prefix} ${var.environment} VM Service Account"
}

resource "google_compute_instance" "app_vm" {
  name                      = "${var.project_prefix}-${var.environment}-vm"
  machine_type              = var.machine_type
  zone                      = var.zone
  tags                      = var.network_tags
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = var.boot_disk_image
      size  = var.boot_disk_size_gb
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = var.subnet_self_link

    access_config {
      nat_ip = var.static_ip
    }
  }

  metadata = {
    ssh-keys       = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
    enable-oslogin = "FALSE"
  }

  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["cloud-platform"]
  }

  labels = {
    project     = var.project_prefix
    environment = var.environment
    managed_by  = "terraform"
  }
}

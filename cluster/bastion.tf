# https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_address
resource "google_compute_address" "bastion_internal_ip" {
  count = var.enable_private_endpoint ? 1 : 0

  name         = "${local.name}-bastion-internal-ip"
  description  = "Internal IP address reserved for Bastion VM"
  address_type = "INTERNAL"
  subnetwork   = google_compute_subnetwork.self.id
  address      = var.bastion_private_ip
}

# https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance
resource "google_compute_instance" "bastion" {
  count = var.enable_private_endpoint ? 1 : 0

  name         = "${local.name}-bastion-vm"
  machine_type = var.machine_type
  zone         = var.single_zone_cluster ? "${var.region}-a" : "${data.google_compute_zones.available.names[0]}-a"

  tags = [
    tolist(google_compute_firewall.fw_ssh.target_tags)[0]
  ]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.self.id
    network_ip = google_compute_address.bastion_internal_ip[0].address
  }

  # metadata_startup_script = <<-EOT
  #     #!/bin/bash
  #     curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  #     echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
  #     sudo apt update
  #     sudo apt install -y telnet kubectl google-cloud-sdk-gke-gcloud-auth-plugin gnupg software-properties-common terraform
  #   EOT
  metadata_startup_script = file("${path.module}/scripts/base_tools_install.sh")
}

# -----------------------------------------------------------------------------
# Provider
# -----------------------------------------------------------------------------
provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  insecure  = var.proxmox_insecure
  api_token = var.proxmox_api_token

  username = var.proxmox_api_token == null ? var.proxmox_username : null
  password = var.proxmox_api_token == null ? var.proxmox_password : null

  # SSH is required for uploading cloud-init snippets to the node
  ssh {
    agent    = var.proxmox_ssh_agent
    username = var.proxmox_ssh_username
  }
}

# -----------------------------------------------------------------------------
# SSH key and password for the VM (cloud-init)
# -----------------------------------------------------------------------------
resource "tls_private_key" "plex_vm" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "random_password" "plex_vm" {
  length           = 16
  override_special = "_%@"
  special          = true
}

# -----------------------------------------------------------------------------
# Ubuntu cloud image (downloaded to Proxmox via API)
# -----------------------------------------------------------------------------
resource "proxmox_virtual_environment_download_file" "ubuntu_jammy" {
  content_type  = "iso"
  datastore_id  = var.snippets_datastore_id
  node_name     = var.node_name
  url           = var.ubuntu_cloud_image_url
  overwrite     = false
}

# -----------------------------------------------------------------------------
# Cloud-init snippet: user + Plex install
# -----------------------------------------------------------------------------
resource "proxmox_virtual_environment_file" "plex_cloud_config" {
  content_type   = "snippets"
  datastore_id   = var.snippets_datastore_id
  node_name      = var.node_name
  source_raw {
    data = <<-EOF
#cloud-config
hostname: ${var.vm_name}
package_update: true
package_upgrade: true

packages:
  - curl
  - gnupg
  - apt-transport-https
  - ca-certificates
  - qemu-guest-agent

users:
  - default
  - name: ubuntu
    groups: sudo
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    ssh_authorized_keys:
      - ${trimspace(tls_private_key.plex_vm.public_key_openssh)}

chpasswd:
  list: |
    ubuntu:${random_password.plex_vm.result}
  expire: false

runcmd:
  - systemctl enable --now qemu-guest-agent
  - curl -fsSL https://downloads.plex.tv/plex-keys/PlexSign.key | gpg --dearmor -o /usr/share/keyrings/plex.gpg
  - echo "deb [signed-by=/usr/share/keyrings/plex.gpg] https://downloads.plex.tv/repo/deb public main" > /etc/apt/sources.list.d/plexmediaserver.list
  - apt-get update
  - apt-get install -y plexmediaserver
  - systemctl enable --now plexmediaserver
  - systemctl status --no-pager plexmediaserver || true
EOF
    file_name = "plex-${var.vm_name}.cloud-config.yaml"
  }
}

# -----------------------------------------------------------------------------
# Plex VM
# -----------------------------------------------------------------------------
resource "proxmox_virtual_environment_vm" "plex" {
  name        = var.vm_name
  description = "Plex Media Server (Terraform)"
  tags        = ["plex", "terraform"]
  node_name   = var.node_name
  vm_id       = var.vm_id

  agent {
    enabled = true
  }
  stop_on_destroy = true

  memory {
    dedicated = var.memory_mb
  }

  cpu {
    cores = var.cores
    type  = "x86-64-v2-AES"
  }

  disk {
    datastore_id = var.datastore_id
    file_id      = proxmox_virtual_environment_download_file.ubuntu_jammy.id
    interface    = "scsi0"
    size         = var.disk_size_gb
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
    user_account {
      username = "ubuntu"
      keys     = [trimspace(tls_private_key.plex_vm.public_key_openssh)]
      password = random_password.plex_vm.result
    }
    user_data_file_id = proxmox_virtual_environment_file.plex_cloud_config.id
  }

  network_device {
    bridge = var.bridge
  }

  operating_system {
    type = "l26"
  }

  serial_device {}
}

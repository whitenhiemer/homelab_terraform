# Proxmox connection
variable "proxmox_endpoint" {
  type        = string
  description = "Proxmox API endpoint (e.g. https://192.168.1.10:8006/)"
}

variable "proxmox_insecure" {
  type        = bool
  default     = true
  description = "Skip TLS verification for Proxmox API (set false in production)"
}

variable "proxmox_username" {
  type        = string
  default     = "root@pam"
  description = "Proxmox API username"
}

variable "proxmox_password" {
  type        = string
  sensitive   = true
  description = "Proxmox API password"
}

# Optional: use API token instead of username/password (set in tfvars or env)
variable "proxmox_api_token" {
  type        = string
  default     = null
  sensitive   = true
  description = "Proxmox API token (e.g. user@realm!tokenid=secret). If set, overrides username/password."
}

# SSH (required for uploading cloud-init snippets)
variable "proxmox_ssh_agent" {
  type        = bool
  default     = true
  description = "Use SSH agent for snippet uploads to Proxmox node"
}

variable "proxmox_ssh_username" {
  type        = string
  default     = null
  description = "SSH username for Proxmox node (defaults to API username). Required when using API token."
}

# VM / node settings
variable "node_name" {
  type        = string
  description = "Proxmox node name (e.g. pve)"
}

variable "vm_id" {
  type        = number
  description = "Proxmox VM ID for the Plex server"
}

variable "vm_name" {
  type        = string
  default     = "plex"
  description = "Name of the Plex VM"
}

variable "bridge" {
  type        = string
  default     = "vmbr0"
  description = "Proxmox bridge for the VM network"
}

variable "datastore_id" {
  type        = string
  default     = "local-lvm"
  description = "Datastore for VM disk"
}

variable "snippets_datastore_id" {
  type        = string
  default     = "local"
  description = "Datastore with Snippets enabled (for cloud-init)"
}

variable "memory_mb" {
  type        = number
  default     = 4096
  description = "VM memory in MB"
}

variable "cores" {
  type        = number
  default     = 2
  description = "Number of CPU cores"
}

variable "disk_size_gb" {
  type        = number
  default     = 32
  description = "Boot disk size in GB"
}

variable "ubuntu_cloud_image_url" {
  type        = string
  default     = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  description = "Ubuntu cloud image URL for the VM"
}

output "plex_vm_id" {
  value       = proxmox_virtual_environment_vm.plex.vm_id
  description = "Proxmox VM ID of the Plex server"
}

output "plex_vm_name" {
  value       = proxmox_virtual_environment_vm.plex.name
  description = "Proxmox VM name"
}

output "plex_vm_ssh_username" {
  value       = "ubuntu"
  description = "SSH username for the Plex VM"
}

output "plex_vm_ssh_private_key" {
  value       = tls_private_key.plex_vm.private_key_pem
  sensitive   = true
  description = "SSH private key for the Plex VM"
}

output "plex_vm_password" {
  value       = random_password.plex_vm.result
  sensitive   = true
  description = "Password for the ubuntu user on the Plex VM"
}

output "plex_web_ui" {
  value       = "http://<VM_IP>:32400/web"
  description = "Plex web UI (replace <VM_IP> with the VM's DHCP-assigned IP from Proxmox or your router)"
}

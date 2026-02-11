# Plex on Proxmox (Terraform)

Terraform config that creates an Ubuntu 22.04 VM on Proxmox and installs **Plex Media Server** via cloud-init.

## Prerequisites

- **Proxmox VE** with a node that has SSH access (for uploading cloud-init snippets).
- **Snippets** enabled on at least one datastore: Datacenter → Storage → select your datastore (e.g. `local`) → Edit → Content: enable **Snippets**.
- **Terraform** 1.0+ and providers: `bpg/proxmox`, `hashicorp/tls`, `hashicorp/random`.

## Quick start

1. **Copy and edit variables**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your Proxmox endpoint, credentials, node name, and VM ID.
   ```

2. **Proxmox credentials**

   - Either set `proxmox_username` and `proxmox_password` in `terraform.tfvars`, or
   - Use an API token: set `proxmox_api_token` and `proxmox_ssh_username` (e.g. `"root"`).

   Do not commit `terraform.tfvars` (it is in `.gitignore`).

3. **SSH for snippet upload**

   The provider must upload a cloud-init snippet to the Proxmox node via SSH. Either:

   - Use SSH agent: `proxmox_ssh_agent = true` and have your key for the Proxmox node loaded in the agent, or
   - Set `PROXMOX_VE_SSH_PRIVATE_KEY` (and optionally `PROXMOX_VE_SSH_USERNAME`) in the environment.

   If you use an API token, you must set `proxmox_ssh_username` (e.g. `"root"`).

4. **Plan and apply**

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

5. **Access Plex**

   - Get the VM’s IP from Proxmox (VM → Summary) or your DHCP server.
   - Open **http://&lt;VM_IP&gt;:32400/web** to complete Plex setup.
   - SSH to the VM: use the `ubuntu` user and the private key or password from `terraform output` (e.g. `terraform output -raw plex_vm_ssh_private_key`).

## Outputs

| Output | Description |
|--------|-------------|
| `plex_vm_id` | Proxmox VM ID |
| `plex_vm_name` | VM name |
| `plex_vm_ssh_username` | SSH user (`ubuntu`) |
| `plex_vm_ssh_private_key` | SSH private key (sensitive) |
| `plex_vm_password` | `ubuntu` user password (sensitive) |
| `plex_web_ui` | Reminder URL for Plex web UI |

## Variables

See `variables.tf` and `terraform.tfvars.example`. Important ones:

- **proxmox_endpoint** – Proxmox API URL (e.g. `https://pve.example.com:8006/`).
- **node_name** – Proxmox node name (e.g. `pve`).
- **vm_id** – Desired VM ID (e.g. `200`).
- **snippets_datastore_id** – Datastore with Snippets enabled (e.g. `local`).

## Optional: media storage

To give Plex access to media on the host or NFS:

1. Add a second disk to the VM (e.g. in Proxmox UI or extra `disk` block), or
2. Mount NFS inside the VM (e.g. via cloud-init `runcmd` or after first boot).

You can extend the cloud-init snippet in `main.tf` (`proxmox_virtual_environment_file.plex_cloud_config`) to add mounts or packages.

## Destroy

```bash
terraform destroy
```

This stops and removes the Plex VM and related resources (cloud image and snippet are left on the node if they were not created only by Terraform).

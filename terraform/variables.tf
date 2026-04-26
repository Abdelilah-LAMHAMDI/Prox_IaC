variable "pm_api_url" {
  type        = string
  description = "URL API Proxmox"
}

variable "pm_user" {
  type        = string
  description = "Utilisateur Proxmox"
}

variable "pm_password" {
  type        = string
  description = "Mot de passe Proxmox"
  sensitive   = true
}

variable "target_node" {
  type        = string
  description = "Nom du noeud Proxmox"
  default     = "homelab"
}

variable "template_vmid" {
  type        = number
  description = "VMID du template cloud-init Proxmox"
  default     = 9000
}

variable "datastore_id" {
  type        = string
  description = "Datastore Proxmox"
  default     = "local-lvm"
}

variable "gateway" {
  type    = string
  default = "192.168.1.254"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "ssh_public_key" {
  type        = string
  description = "Clé publique SSH à injecter"
}

variable "ci_user" {
  type    = string
  default = "ubuntu"
}

variable "nameserver" {
  type    = string
  default = "192.168.1.254"
}

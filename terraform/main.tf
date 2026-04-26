locals {
  vms = {
    k8s-master = {
      vmid   = 310
      ip     = "192.168.1.30/24"
      cores  = 2
      memory = 4096
      disk   = "25G"
      role   = "master"
    }
    k8s-worker1 = {
      vmid   = 311
      ip     = "192.168.1.31/24"
      cores  = 2
      memory = 4096
      disk   = "25G"
      role   = "worker"
    }
    k8s-worker2 = {
      vmid   = 312
      ip     = "192.168.1.32/24"
      cores  = 2
      memory = 4096
      disk   = "25G"
      role   = "worker"
    }
  }
}

resource "proxmox_vm_qemu" "k8s_nodes" {
  for_each    = local.vms
  name        = each.key
  target_node = var.target_node
  clone       = var.vm_template
  vmid        = each.value.vmid
  agent       = 1
  os_type     = "cloud-init"
  onboot      = true
  scsihw      = "virtio-scsi-pci"

  cores   = each.value.cores
  sockets = 1
  memory  = each.value.memory
  cpu_type = "host"

  disk {
    slot     = "scsi0"
    size     = each.value.disk
    type     = "disk"
    storage  = "local-lvm"
    iothread = true
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.bridge
  }

  ipconfig0  = "ip=${each.value.ip},gw=${var.gateway}"
  nameserver = var.nameserver
  ciuser     = var.ci_user
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [
      network,
    ]
  }
}

resource "local_file" "inventory_ini" {
  filename = "${path.module}/../ansible/inventory/hosts.ini"
  content = templatefile("${path.module}/inventory.tmpl", {
    master_name  = "k8s-master"
    master_ip    = split("/", local.vms["k8s-master"].ip)[0]
    worker1_name = "k8s-worker1"
    worker1_ip   = split("/", local.vms["k8s-worker1"].ip)[0]
    worker2_name = "k8s-worker2"
    worker2_ip   = split("/", local.vms["k8s-worker2"].ip)[0]
    ssh_user     = var.ci_user
  })
}

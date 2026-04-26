locals {
  vms = {
    k8s-master = {
      vm_id  = 310
      ip     = "192.168.1.30"
      cores  = 2
      memory = 4096
      disk   = 25
      role   = "master"
    }

    k8s-worker1 = {
      vm_id  = 311
      ip     = "192.168.1.31"
      cores  = 2
      memory = 4096
      disk   = 25
      role   = "worker"
    }

    k8s-worker2 = {
      vm_id  = 312
      ip     = "192.168.1.32"
      cores  = 2
      memory = 4096
      disk   = 25
      role   = "worker"
    }
  }
}

resource "proxmox_virtual_environment_vm" "k8s_nodes" {
  for_each = local.vms

  name      = each.key
  node_name = var.target_node
  vm_id     = each.value.vm_id

  started    = true
  on_boot    = true
  boot_order = ["scsi0"]

  clone {
    vm_id = var.template_vmid
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.datastore_id
    interface    = "scsi0"
    size         = each.value.disk
  }

  network_device {
    bridge = var.bridge
    model  = "virtio"
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = var.gateway
      }
    }

    user_account {
      username = var.ci_user
      keys     = [var.ssh_public_key]
    }

    dns {
      servers = [var.nameserver]
    }
  }
}

resource "local_file" "inventory_ini" {
  filename = "${path.module}/../ansible/inventory/hosts.ini"

  content = templatefile("${path.module}/inventory.tmpl", {
    master_name  = "k8s-master"
    master_ip    = local.vms["k8s-master"].ip
    worker1_name = "k8s-worker1"
    worker1_ip   = local.vms["k8s-worker1"].ip
    worker2_name = "k8s-worker2"
    worker2_ip   = local.vms["k8s-worker2"].ip
    ssh_user     = var.ci_user
  })
}

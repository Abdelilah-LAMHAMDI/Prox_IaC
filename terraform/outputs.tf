output "k8s_master_ip" {
  value = "192.168.1.30"
}

output "k8s_worker_ips" {
  value = ["192.168.1.31", "192.168.1.32"]
}

output "generated_inventory" {
  value = "${path.module}/../ansible/inventory/hosts.ini"
}

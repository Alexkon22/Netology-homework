data "yandex_compute_image" "alma" {
  family = "almalinux-9"
}

resource "yandex_vpc_network" "net" {
  name = "ansible-net"
}

resource "yandex_vpc_subnet" "subnet" {
  name           = "ansible-subnet"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.net.id
  v4_cidr_blocks = ["10.0.10.0/24"]
}

resource "yandex_vpc_security_group" "sg" {
  name       = "ansible-sg"
  network_id = yandex_vpc_network.net.id

  ingress {
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    protocol       = "TCP"
    port           = 8123
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    protocol       = "ANY"
    v4_cidr_blocks = ["10.0.10.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

locals {
  ssh_key = chomp(file("~/.ssh/id_ed25519.pub"))
  vms = {
    "clickhouse-01" = { memory = 4, disk_type = "network-hdd" }
    "vector-01"     = { memory = 2, disk_type = "network-hdd" }
    "lighthouse-01" = { memory = 2, disk_type = "network-ssd" }
  }
}

resource "yandex_compute_instance" "vm" {
  for_each    = local.vms
  name        = each.key
  hostname    = each.key
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores         = 2
    memory        = each.value.memory
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.alma.image_id
      size     = 10
      type     = each.value.disk_type
    }
  }

  scheduling_policy {
    preemptible = true
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.sg.id]
  }

  metadata = {
    user-data = <<-EOT
      #cloud-config
      users:
        - name: alex
          groups: wheel
          shell: /bin/bash
          sudo: ALL=(ALL) NOPASSWD:ALL
          ssh_authorized_keys:
            - ${local.ssh_key}
    EOT
  }
}

output "ips" {
  value = { for name, vm in yandex_compute_instance.vm : name => vm.network_interface[0].nat_ip_address }
}

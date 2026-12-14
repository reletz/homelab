variable "ssh_keys" { type = list(string) }
variable "setup" { default = true }

resource "proxmox_virtual_environment_vm" "kali" {
  name      = "kali"
  node_name = "proxmox-homelab"
  vm_id     = 176

  clone { vm_id = 9001 }
  cpu {
    cores = 2
    type  = "host"
  }
  memory { dedicated = 2048 }
  serial_device {}
  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 40
  }
  network_device { bridge = "vmbr0" }
  network_device { bridge = "vmbr1" }

  initialization {
    datastore_id = "local-lvm"
    dns { servers = ["9.9.9.9"] }
    user_account {
      username = "kali"
      keys     = var.ssh_keys
    }
    ip_config {
      ipv4 {
        address = "192.168.0.176/24"
        gateway = "192.168.0.1"
      }
    }
    ip_config {
      ipv4 { address = "10.10.10.10/24" }
    }
  }
}

resource "proxmox_virtual_environment_container" "juice" {
  node_name    = "proxmox-homelab"
  vm_id        = 175
  unprivileged = true

  features { nesting = true }
  cpu { cores = 1 }
  memory { dedicated = 1024 }
  disk {
    datastore_id = "local-lvm"
    size         = 8
  }
  network_interface {
    name   = "eth0"
    bridge = var.setup ? "vmbr0" : "vmbr1"
  }
  operating_system {
    template_file_id = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    type             = "debian"
  }
  initialization {
    hostname = "juice"
    ip_config {
      ipv4 {
        address = var.setup ? "192.168.0.175/24" : "10.10.10.20/24"
        gateway = var.setup ? "192.168.0.1" : null
      }
    }
    user_account { keys = var.ssh_keys }
  }
}

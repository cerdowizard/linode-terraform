packer {
  required_plugins {
    digitalocean = {
      source  = "github.com/digitalocean/digitalocean"
      version = ">= 1.0.4"
    }
  }
}

variable "do_token" {
  type = string
}

source "digitalocean" "ubuntu" {
  api_token    = var.do_token
  image        = "ubuntu-22-04-x64"
  region       = "nyc3"
  size         = "s-1vcpu-1gb"
  ssh_username = "root"

  snapshot_name = "golden-app-{{timestamp}}"
}

build {
  sources = ["source.digitalocean.ubuntu"]

  # Install packages
  provisioner "shell" {
    inline = [
      "apt update",
      "apt install -y docker.io cloud-init curl",
      "systemctl enable docker",
      "systemctl start docker",
      "mkdir -p /opt/myapp"
    ]
  }

  # Upload bootstrap script
  provisioner "file" {
    source      = "bootstrap-app.sh"
    destination = "/opt/myapp/bootstrap-app.sh"
  }

  # Upload systemd service
  provisioner "file" {
    source      = "myapp.service"
    destination = "/etc/systemd/system/myapp.service"
  }

  # Final setup
  provisioner "shell" {
    inline = [
      "chmod +x /opt/myapp/bootstrap-app.sh",
      "systemctl daemon-reload",
      "systemctl enable myapp.service",
      "cloud-init clean"
    ]
  }
}
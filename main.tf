terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.84"
    }
  }
}

provider "digitalocean" {
  token = var.digitalocean_token
}

resource "digitalocean_droplet" "node" {
  image    = var.golden_image
  name     = "node-1"
  region   = "nyc3"
  size     = "s-1vcpu-1gb"
  ssh_keys = var.ssh_keys

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    registry_image = var.registry_image
    image_tag      = var.image_tag
    app_port       = var.app_port
  })
}

output "ip" {
  value = digitalocean_droplet.node.ipv4_address
}
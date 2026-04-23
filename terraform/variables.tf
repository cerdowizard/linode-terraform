variable "digitalocean_token" {
  type      = string
  sensitive = true
}

variable "golden_image" {
  type = string
}

variable "ssh_keys" {
  type = list(string)
}

variable "registry_image" {
  type = string
}

variable "image_tag" {
  type = string
}

variable "app_port" {
  type = string
}
locals {
  common_labels = {
    "thesis.project"      = var.project_name
    "thesis.environment"  = "experiment"
    "thesis.architecture" = "hybrid-lite-simulation"
    "thesis.managed-by"   = "terraform-or-opentofu"
  }
}

resource "docker_image" "private_client" {
  name         = var.alpine_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_network" "private_site" {
  name     = "${var.project_name}-private"
  internal = true

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_network" "cloud_side" {
  name     = "${var.project_name}-cloud"
  internal = true

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "private_client" {
  name  = "${var.project_name}-private-client"
  image = docker_image.private_client.image_id

  command  = ["sh", "-c", "while true; do sleep 3600; done"]
  must_run = true

  networks_advanced {
    name    = docker_network.private_site.name
    aliases = ["private-client"]
  }

  dynamic "labels" {
    for_each = merge(local.common_labels, { "thesis.role" = "private-client" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "cloud_service" {
  name  = "${var.project_name}-cloud-service"
  image = docker_image.nginx.image_id

  must_run = true

  volumes {
    host_path      = abspath("${path.root}/../../config/cloud-content/status.txt")
    container_path = "/usr/share/nginx/html/status.txt"
    read_only      = true
  }

  networks_advanced {
    name    = docker_network.cloud_side.name
    aliases = ["cloud-service"]
  }

  dynamic "labels" {
    for_each = merge(local.common_labels, { "thesis.role" = "cloud-service" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "gateway" {
  name  = "${var.project_name}-gateway"
  image = docker_image.nginx.image_id

  must_run = true

  volumes {
    host_path      = abspath("${path.root}/../../config/gateway.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  networks_advanced {
    name    = docker_network.private_site.name
    aliases = ["hybrid-gateway"]
  }

  networks_advanced {
    name    = docker_network.cloud_side.name
    aliases = ["hybrid-gateway"]
  }

  dynamic "labels" {
    for_each = merge(local.common_labels, { "thesis.role" = "gateway" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}


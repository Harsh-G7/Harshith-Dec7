locals {
  project_name = "harshith-dec7"
}

resource "docker_image" "python" {
  name         = "python:3.12-slim"
  keep_locally = false
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = false
}

resource "docker_network" "secure_web" {
  name = "${local.project_name}-network"
}

resource "docker_container" "app" {
  name    = "app"
  image   = docker_image.python.image_id
  restart = "unless-stopped"

  command = [
    "sh",
    "-c",
    "pip install --no-cache-dir -r /app/requirements.txt && exec gunicorn --chdir /app --bind 0.0.0.0:5000 --workers 2 --access-logfile - app:app"
  ]

  env = [
    "PYTHONDONTWRITEBYTECODE=1",
    "PYTHONUNBUFFERED=1"
  ]

  mounts {
    target    = "/app"
    source    = abspath("${path.module}/app")
    type      = "bind"
    read_only = true
  }

  networks_advanced {
    name    = docker_network.secure_web.name
    aliases = ["app"]
  }
}

resource "docker_container" "web" {
  name    = "web"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  ports {
    internal = 80
    external = var.host_port
    ip       = "127.0.0.1"
    protocol = "tcp"
  }

  mounts {
    target    = "/etc/nginx/conf.d/default.conf"
    source    = abspath("${path.module}/nginx/default.conf")
    type      = "bind"
    read_only = true
  }

  networks_advanced {
    name    = docker_network.secure_web.name
    aliases = ["web"]
  }

  depends_on = [docker_container.app]
}


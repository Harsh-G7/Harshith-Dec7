output "application_url" {
  description = "Loopback-only URL for the Nginx reverse proxy."
  value       = "http://127.0.0.1:${var.host_port}"
}

output "health_url" {
  description = "Flask health endpoint reached through Nginx."
  value       = "http://127.0.0.1:${var.host_port}/health"
}

output "docker_network_name" {
  description = "Custom network shared by the two containers."
  value       = docker_network.secure_web.name
}

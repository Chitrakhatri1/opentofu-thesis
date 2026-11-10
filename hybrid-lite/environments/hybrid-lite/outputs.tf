output "project_name" {
  value       = var.project_name
  description = "Project label used by independent cleanup verification."
}

output "private_client_name" {
  value       = docker_container.private_client.name
  description = "Simulated private/on-premises client container."
}

output "cloud_service_name" {
  value       = docker_container.cloud_service.name
  description = "Simulated public-cloud-side service container."
}

output "gateway_name" {
  value       = docker_container.gateway.name
  description = "Gateway container attached to both zones."
}

output "private_network_name" {
  value       = docker_network.private_site.name
  description = "Internal private-site Docker network."
}

output "cloud_network_name" {
  value       = docker_network.cloud_side.name
  description = "Internal cloud-side Docker network."
}


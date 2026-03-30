output "cluster_id" {
  description = "Unique identifier of the GKE cluster"
  value       = google_container_cluster.autopilot.id
}

output "cluster_name" {
  description = "Name of the GKE cluster"
  value       = google_container_cluster.autopilot.name
}

output "cluster_endpoint" {
  description = "Endpoint for the GKE cluster master"
  value       = google_container_cluster.autopilot.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded public certificate of the cluster CA"
  value       = google_container_cluster.autopilot.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "network_name" {
  description = "Name of the VPC network"
  value       = google_compute_network.main.name
}

output "subnet_name" {
  description = "Name of the GKE subnet"
  value       = google_compute_subnetwork.gke.name
}

output "workload_identity_pool" {
  description = "Workload Identity pool for the cluster"
  value       = "${var.gcp_project_id}.svc.id.goog"
}

output "cluster_location" {
  description = "Location (region) of the cluster"
  value       = google_container_cluster.autopilot.location
}

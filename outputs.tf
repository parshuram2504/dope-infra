output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = try(module.eks[0].cluster_name, null)
}

output "cluster_endpoint" {
  description = "Endpoint for the EKS Kubernetes API."
  value       = try(module.eks[0].cluster_endpoint, null)
}

output "cluster_certificate_authority_data" {
  description = "Certificate authority data for the EKS cluster."
  value       = try(module.eks[0].cluster_certificate_authority, null)
  sensitive   = true
}

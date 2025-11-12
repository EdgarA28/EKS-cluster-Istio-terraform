# OUTPUTS

output "cluster_name" {
  value = module.eks.cluster_name
}


# output "kubeconfig" {
#   value = module.eks.kubeconfig
# }

output "cluster_endpoint" {
  description = "Endpoint for the EKS API server"
  value       = module.eks.cluster_endpoint
}

# output "kubeconfig_command" {
#   description = "Command to update kubeconfig"
#   value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${module.eks.cluster_region}"
# }

# output "worker_node_instance_ids" {
#   description = "IDs of the worker instances"
#   value       = module.eks.eks_managed_node_groups_workers_instance_ids
# }
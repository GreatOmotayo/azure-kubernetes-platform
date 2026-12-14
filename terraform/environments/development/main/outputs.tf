output "grafana_endpoint" {
  value = module.grafana.grafana_endpoint
}

output "aks_cluster_id" {
  value = module.aks.cluster_id
}

output "postgresql_fqdn" {
  value = module.postgresql.fully_qualified_domain_name
}

output "log_analytics_workspace_resource_id" {
  value = module.log_analytics.law-id
}
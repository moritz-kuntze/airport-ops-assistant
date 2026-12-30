output "resource_group_name" {
  value = azurerm_resource_group.app.name
}

output "app_url" {
  description = "Public URL of the Container App."
  value       = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}

# Microsoft Foundry resource with one model deployment, keyless.
# The Container App calls the model with a user-assigned managed identity.

locals {
  # Stable, unique suffix without an extra provider: derived from the resource group ID.
  ai_suffix = substr(md5(azurerm_resource_group.app.id), 0, 6)
  ai_name   = "ais-airport-ops-${local.ai_suffix}"
}

resource "azurerm_cognitive_account" "ai" {
  name                  = local.ai_name
  location              = azurerm_resource_group.app.location
  resource_group_name   = azurerm_resource_group.app.name
  kind                  = "AIServices"
  sku_name              = "S0"
  custom_subdomain_name = local.ai_name
  local_auth_enabled    = false
  tags                  = local.tags
}

# The code calls "classifier"; the model behind it can be swapped here.
resource "azurerm_cognitive_deployment" "classifier" {
  name                   = "classifier"
  cognitive_account_id   = azurerm_cognitive_account.ai.id
  version_upgrade_option = "NoAutoUpgrade"

  model {
    format  = "OpenAI"
    name    = "gpt-5.4-mini"
    version = "2026-03-17"
  }

  sku {
    name     = "DataZoneStandard"
    capacity = 10
  }
}

# The app's identity, with its own lifecycle: it exists, and has its permission,
# before the app starts using it.
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-airport-ops-assistant"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  tags                = local.tags
}

# Allowed by the constrained delegation in the lab: this role, to a service principal.
resource "azurerm_role_assignment" "app_openai_user" {
  scope                = azurerm_cognitive_account.ai.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
  principal_type       = "ServicePrincipal"
  description          = "Lets the ops assistant call its models with its managed identity."
}

output "ai_endpoint" {
  description = "Endpoint of the Foundry resource."
  value       = azurerm_cognitive_account.ai.endpoint
}

output "ai_deployment" {
  description = "Deployment name the code uses."
  value       = azurerm_cognitive_deployment.classifier.name
}

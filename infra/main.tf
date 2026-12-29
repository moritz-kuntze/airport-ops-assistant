locals {
  tags = {
    project    = "airport-ops-assistant"
    managed_by = "terraform"
    owner      = "moritz-kuntze"
  }
}

resource "azurerm_resource_group" "app" {
  name     = "rg-airport-ops-assistant"
  location = var.location
  tags     = local.tags
}

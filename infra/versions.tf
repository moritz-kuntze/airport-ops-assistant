terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-airport-tfstate"
    storage_account_name = "stairporttfbxcc3f"
    container_name       = "tfstate"
    key                  = "airport-ops-assistant.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id

  # Providers are registered once by hand (Microsoft.App, Microsoft.OperationalInsights).
  # The CI identity has no subscription-wide rights, so Terraform must not try.
  resource_provider_registrations = "none"
}

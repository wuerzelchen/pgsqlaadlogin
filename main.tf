locals {
  admin_group = "f1689ee4-3ea5-4630-8766-429bf6f239a7"

  tags = {
    environment = "Demo"
    project     = "PostgreSQL-AAD-Admin"
    directory   = "Samples/Azure/pgsqladminuser"
  }
}

data "azurerm_client_config" "current" {}

data "azuread_group" "pg_admins" {
  object_id = local.admin_group
}

resource "azurerm_resource_group" "example" {
  name     = "example-resources"
  location = "Sweden Central"
  tags     = local.tags
}

resource "azurerm_postgresql_flexible_server" "example" {
  name                = "example-fs342324423"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  storage_mb          = 32768
  version             = "18"
  sku_name            = "GP_Standard_D2s_v3"
  zone                = "2"

  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    tenant_id                     = data.azurerm_client_config.current.tenant_id
  }
  tags = local.tags
}

resource "azurerm_postgresql_flexible_server_configuration" "entra_group_sync" {
  name      = "pgaadauth.enable_group_sync"
  server_id = azurerm_postgresql_flexible_server.example.id
  value     = "on"

  depends_on = [
    azurerm_postgresql_flexible_server_active_directory_administrator.example,
  ]
}
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "example" {
  server_name         = azurerm_postgresql_flexible_server.example.name
  resource_group_name = azurerm_resource_group.example.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = data.azuread_group.pg_admins.object_id
  principal_name      = data.azuread_group.pg_admins.display_name
  principal_type      = "Group"
}

output "postgres_host" {
  description = "PostgreSQL server host (FQDN) for clients like DBeaver"
  value       = azurerm_postgresql_flexible_server.example.fqdn
}

output "postgres_port" {
  description = "PostgreSQL port"
  value       = 5432
}

output "postgres_database" {
  description = "Default database name (create additional DBs as needed)"
  value       = "postgres"
}

output "postgres_sslmode" {
  description = "Recommended SSL mode for Azure Database for PostgreSQL"
  value       = "require"
}

output "dbeaver_jdbc_url" {
  description = "JDBC URL template for DBeaver"
  value       = "jdbc:postgresql://${azurerm_postgresql_flexible_server.example.fqdn}:5432/postgres?sslmode=require"
}

output "azure_tenant_id" {
  description = "Microsoft Entra tenant id used for authentication"
  value       = data.azurerm_client_config.current.tenant_id
}

output "entra_admin_group" {
  description = "Entra group configured as PostgreSQL AAD admin"
  value = {
    display_name = data.azuread_group.pg_admins.display_name
    object_id    = data.azuread_group.pg_admins.object_id
  }
}

output "server_info" {
  description = "Azure resource identifiers"
  value = {
    resource_group = azurerm_resource_group.example.name
    location       = azurerm_resource_group.example.location
    server_name    = azurerm_postgresql_flexible_server.example.name
    server_id      = azurerm_postgresql_flexible_server.example.id
  }
}

output "dbeaver_notes" {
  description = "High-level steps for connecting with DBeaver using Entra-only auth"
  value       = <<EOT
DBeaver settings (PostgreSQL driver):
- Host: ${azurerm_postgresql_flexible_server.example.fqdn}
- Port: 5432
- Database: postgres (or your DB name)
- SSL: require

Auth note (Entra-only):
- This server has password auth disabled.
- Use a DBeaver setup that can acquire an Entra access token for PostgreSQL and pass it as the password.
  (Exact UI varies by DBeaver version/driver/plugin.)
EOT
}

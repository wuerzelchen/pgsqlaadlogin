# Azure PostgreSQL Flexible Server (Entra-only) via Terraform

This repo provisions an **Azure Database for PostgreSQL – Flexible Server** configured for **Microsoft Entra authentication only** (password auth disabled) and sets a **Microsoft Entra Group** as the PostgreSQL Entra administrator.

It also enables **group sync** so users can sign in using the **group name** as the PostgreSQL username.

## What gets created

- Resource Group
- PostgreSQL Flexible Server
  - `authentication.active_directory_auth_enabled = true`
  - `authentication.password_auth_enabled = false`
- Entra administrator (Group)
- Server configuration: `pgaadauth.enable_group_sync = on`

## Prerequisites

- Terraform 1.x
- Azure CLI logged in: `az login`
- Permission to create PostgreSQL Flexible Server resources in the target subscription
- A Microsoft Entra group that will be set as the PostgreSQL Entra admin

Providers are pinned in [provider.tf](provider.tf):
- `hashicorp/azurerm ~> 4.56`
- `hashicorp/azuread ~> 3.7`

## Configure

1. Update the subscription if needed
   - Edit `subscription_id` in [provider.tf](provider.tf), or
   - Remove it and rely on environment variables (e.g. `ARM_SUBSCRIPTION_ID`).

2. Set the Entra admin group
   - Edit `locals.admin_group` (object id) in [main.tf](main.tf).

3. (Optional) Adjust naming/region
   - Resource group location and server name are in [main.tf](main.tf).

## Deploy

```bash
terraform init
terraform plan
terraform apply
```

## Connection info for DBeaver (Entra-only)

After apply, you can get connection values from outputs:

```bash
terraform output postgres_host
terraform output postgres_port
terraform output postgres_database
terraform output dbeaver_jdbc_url
terraform output entra_admin_group
```

### Username and password/token

**Important:** With Entra-only authentication, you **do not** use a PostgreSQL password.

- **Username**:
  - For *group login*: use the **Entra group display name** (the same value you see in `entra_admin_group.display_name`).
  - For *user login*: use your Entra user principal name (UPN), depending on your org’s practices.

- **Password**: an **Entra access token** for Azure Database for PostgreSQL.

You can obtain a token with Azure CLI:

```bash
az account get-access-token --resource-type oss-rdbms --query accessToken -o tsv
```

Paste the resulting token into DBeaver’s password field for the connection.

### SSL

Azure PostgreSQL Flexible Server requires TLS for Entra auth.
In DBeaver, set SSL mode to `require` (see `postgres_sslmode` output).

## Notes about group sync

This project enables group sync via the server parameter `pgaadauth.enable_group_sync`.

- Group membership synchronization can take a short time after provisioning/changes.
- If a group member cannot connect immediately, wait a few minutes and retry.

## Clean up

```bash
terraform destroy
```

## Files

- [main.tf](main.tf) – server, Entra admin group, group sync config
- [outputs.tf](outputs.tf) – connection outputs for tooling (DBeaver/JDBC)
- [provider.tf](provider.tf) – provider versions and Azure subscription selection
- [.gitignore](.gitignore) – ignores Terraform state and local artifacts

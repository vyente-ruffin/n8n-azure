# n8n on Azure App Service

Deploy [n8n](https://n8n.io/) workflow automation platform to Azure App Service using Infrastructure as Code (Bicep).

## What This Deploys

- **Azure App Service Plan** (Linux, B1 tier by default)
- **Azure Web App** running n8n Docker container
- **Auto-updates** from Docker Hub via webhook
- **HTTPS** enabled by default

## Prerequisites

- Azure subscription
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) installed
- Bash terminal (macOS/Linux) or WSL (Windows)

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/n8n-azure.git
cd n8n-azure
```

### 2. Login to Azure

```bash
az login
az account set --subscription "YOUR_SUBSCRIPTION_NAME_OR_ID"
```

### 3. Create a Resource Group

```bash
az group create --name n8n-rg --location westus3
```

### 4. Deploy n8n

```bash
az deployment group create \
  --resource-group n8n-rg \
  --template-file deploy-n8n.bicep \
  --parameters webAppName='my-n8n-app'
```

> **Note:** `webAppName` must be globally unique. It becomes `https://my-n8n-app.azurewebsites.net`

### 5. Access n8n

After deployment (~2-3 minutes), access your n8n instance at:
```
https://YOUR_APP_NAME.azurewebsites.net
```

## Configuration Options

| Parameter | Default | Description |
|-----------|---------|-------------|
| `location` | `westus3` | Azure region |
| `appServicePlanName` | `n8n-plan` | App Service Plan name |
| `webAppName` | `n8n-vs-enterprise` | Web App name (must be globally unique) |
| `appServicePlanSku` | `B1` | SKU tier (B1, B2, B3, S1, S2, S3, P0v3, P1v3) |
| `dockerImage` | `n8nio/n8n:latest` | Docker image to deploy |
| `timezone` | `America/Los_Angeles` | Timezone for n8n |

### Custom Deployment Example

```bash
az deployment group create \
  --resource-group n8n-rg \
  --template-file deploy-n8n.bicep \
  --parameters \
    webAppName='company-n8n' \
    appServicePlanSku='B2' \
    timezone='America/New_York'
```

## Estimated Costs

| SKU | vCPU | RAM | Monthly Cost (approx) |
|-----|------|-----|----------------------|
| B1 | 1 | 1.75 GB | ~$13 |
| B2 | 2 | 3.5 GB | ~$26 |
| S1 | 1 | 1.75 GB | ~$70 |

> Costs vary by region. Use the [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) for exact estimates.

## Architecture

```
┌─────────────────────────────────────────────┐
│              Azure App Service              │
│  ┌───────────────────────────────────────┐  │
│  │         n8n Docker Container          │  │
│  │         (n8nio/n8n:latest)            │  │
│  │              Port 5678                │  │
│  └───────────────────────────────────────┘  │
│                     │                       │
│              App Service Plan               │
│               (Linux, B1+)                  │
└─────────────────────────────────────────────┘
                      │
                   HTTPS
                      │
              ┌───────┴───────┐
              │   Internet    │
              └───────────────┘
```

## n8n Environment Variables

The deployment configures these n8n settings:

| Variable | Value | Purpose |
|----------|-------|---------|
| `N8N_EDITOR_BASE_URL` | App URL | Editor access URL |
| `WEBHOOK_URL` | App URL | Webhook endpoint |
| `N8N_COMMUNITY_PACKAGES_ALLOW` | `true` | Enable community nodes |
| `N8N_COMMUNITY_PACKAGES_ALLOW_TOOL_USAGE` | `true` | Allow community nodes as AI tools |
| `N8N_DEFAULT_BINARY_DATA_MODE` | `filesystem` | Binary data storage |
| `DOCKER_ENABLE_CI` | `true` | Auto-update on new Docker image |

## Limitations

- **No persistent storage** - Workflows stored in SQLite inside container (lost on restart)
- **For production**, consider:
  - Azure Database for PostgreSQL for persistent workflow storage
  - Azure Files for persistent binary data
  - Azure Key Vault for secrets management

## Cleanup

To delete all resources:

```bash
az group delete --name n8n-rg --yes --no-wait
```

## License

MIT

## Related Resources

- [n8n Documentation](https://docs.n8n.io/)
- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Bicep Documentation](https://docs.microsoft.com/azure/azure-resource-manager/bicep/)

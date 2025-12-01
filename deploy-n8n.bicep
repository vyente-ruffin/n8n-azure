// n8n Deployment to Azure App Service
// Deploys n8n workflow automation with auto-updates from Docker Hub
// Use: az deployment group create --resource-group n8n --template-file deploy-n8n.bicep

@description('Location for all resources (use westus3 - has quota available)')
param location string = 'westus3'

@description('App Service Plan name')
param appServicePlanName string = 'n8n-plan'

@description('Web App name (must be globally unique)')
param webAppName string = 'n8n-vs-enterprise'

@description('App Service Plan SKU (B1 recommended for cost/performance)')
@allowed([
  'B1'
  'B2'
  'B3'
  'S1'
  'S2'
  'S3'
  'P0v3'
  'P1v3'
])
param appServicePlanSku string = 'B1'

@description('Docker image to deploy')
param dockerImage string = 'n8nio/n8n:latest'

@description('Timezone for n8n')
param timezone string = 'America/Los_Angeles'

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: appServicePlanSku
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

// Web App
resource webApp 'Microsoft.Web/sites@2024-04-01' = {
  name: webAppName
  location: location
  kind: 'app,linux,container'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOCKER|${dockerImage}'
      alwaysOn: false
      appSettings: [
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://index.docker.io/v1'
        }
        {
          name: 'DOCKER_ENABLE_CI'
          value: 'true'
        }
        {
          name: 'WEBSITES_ENABLE_APP_SERVICE_STORAGE'
          value: 'false'
        }
        {
          name: 'WEBSITES_PORT'
          value: '5678'
        }
        {
          name: 'N8N_EDITOR_BASE_URL'
          value: 'https://${webAppName}.azurewebsites.net'
        }
        {
          name: 'WEBHOOK_URL'
          value: 'https://${webAppName}.azurewebsites.net/'
        }
        {
          name: 'N8N_COMMUNITY_PACKAGES_ALLOW'
          value: 'true'
        }
        {
          name: 'N8N_COMMUNITY_PACKAGES_ALLOW_TOOL_USAGE'
          value: 'true'
        }
        {
          name: 'N8N_DEFAULT_BINARY_DATA_MODE'
          value: 'filesystem'
        }
        {
          name: 'TZ'
          value: timezone
        }
      ]
    }
  }
}

// Outputs
output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
output webhookUrl string = 'https://${webApp.properties.defaultHostName}/docker/hook'
output appServicePlanId string = appServicePlan.id
output webAppName string = webApp.name

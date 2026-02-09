param location string = resourceGroup().location
param environment string = 'prod'
param containerRegistryName string
param containerImageName string = 'az204-api'
param containerImageTag string = 'latest'
param appInsightsKey string
param containerInstanceName string = 'az204-api-aci'
param cpuCores int = 1
param memoryGb int = 1
param port int = 8080

// Reference existing Container Registry
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: containerRegistryName
}

// Azure Container Instance
resource containerInstance 'Microsoft.ContainerInstance/containerGroups@2023-05-01' = {
  name: containerInstanceName
  location: location
  properties: {
    containers: [
      {
        name: 'api'
        properties: {
          image: '${containerRegistry.properties.loginServer}/${containerImageName}:${containerImageTag}'
          resources: {
            requests: {
              cpu: cpuCores
              memoryInGb: memoryGb
            }
          }
          ports: [
            {
              port: port
              protocol: 'TCP'
            }
          ]
          environmentVariables: [
            {
              name: 'PORT'
              value: string(port)
            }
            {
              name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
              secureValue: appInsightsKey
            }
            {
              name: 'ASPNETCORE_ENVIRONMENT'
              value: 'Production'
            }
          ]
        }
      }
    ]
    osType: 'Linux'
    restartPolicy: 'Always'
    imageRegistryCredentials: [
      {
        server: containerRegistry.properties.loginServer
        username: containerRegistry.listCredentials().username
        password: containerRegistry.listCredentials().passwords[0].value
      }
    ]
    ipAddress: {
      type: 'Public'
      ports: [
        {
          port: port
          protocol: 'TCP'
        }
      ]
      dnsNameLabel: containerInstanceName
    }
  }
}

output containerUrl string = '${containerInstance.properties.ipAddress.fqdn}:${port}'
output publicIp string = containerInstance.properties.ipAddress.ip

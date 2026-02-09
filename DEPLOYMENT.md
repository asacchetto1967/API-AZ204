# Azure Deployment Guide

This document provides instructions for deploying the ASP.NET Core Web API to Azure Container Registry and Azure Container Instances.

## Prerequisites

- Azure CLI installed and authenticated: `az login`
- Docker installed
- Azure subscription with permissions to create resources
- Application Insights instance created (for monitoring)

## Step 1: Create Azure Container Registry

```bash
# Create a resource group
az group create --name myresourcegroup --location eastus

# Create Azure Container Registry
az acr create --resource-group myresourcegroup --name myregistry --sku Basic
```

## Step 2: Build and Push Image to ACR

```bash
# Build image and push directly to ACR
az acr build --registry myregistry --image az204-api:latest .

# Or build locally and push
docker build -t myregistry.azurecr.io/az204-api:latest .
docker push myregistry.azurecr.io/az204-api:latest
```

## Step 3: Create Application Insights (Optional)

```bash
# Create Application Insights resource
az monitor app-insights component create \
  --app az204-appinsights \
  --location eastus \
  --resource-group myresourcegroup

# Get the Instrumentation Key
APPINSIGHTS_KEY=$(az monitor app-insights component show \
  --app az204-appinsights \
  --resource-group myresourcegroup \
  --query "instrumentationKey" -o tsv)
```

## Step 4: Deploy to Container Instances

### Option A: Using Azure CLI

```bash
# Get ACR credentials
REGISTRY_URL="myregistry.azurecr.io"
REGISTRY_USERNAME=$(az acr credential show --name myregistry --query "username" -o tsv)
REGISTRY_PASSWORD=$(az acr credential show --name myregistry --query "passwords[0].value" -o tsv)

# Deploy container
az container create \
  --resource-group myresourcegroup \
  --name az204-api-aci \
  --image ${REGISTRY_URL}/az204-api:latest \
  --cpu 1 \
  --memory 1 \
  --port 8080 \
  --protocol TCP \
  --registry-login-server ${REGISTRY_URL} \
  --registry-username ${REGISTRY_USERNAME} \
  --registry-password ${REGISTRY_PASSWORD} \
  --environment-variables \
    PORT=8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    APPINSIGHTS_INSTRUMENTATIONKEY=${APPINSIGHTS_KEY} \
  --dns-name-label az204-api
```

### Option B: Using Bicep (Infrastructure as Code)

```bash
# Update parameters.json with your values
# Then deploy
az deployment group create \
  --resource-group myresourcegroup \
  --template-file bicep/main.bicep \
  --parameters bicep/parameters.json
```

## Step 5: Verify Deployment

```bash
# Check container status
az container show \
  --resource-group myresourcegroup \
  --name az204-api-aci

# Get the public URL
az container show \
  --resource-group myresourcegroup \
  --name az204-api-aci \
  --query "ipAddress.fqdn" -o tsv

# Test the API
curl http://<container-fqdn>:8080/weatherforecast
```

## Monitoring

Access Application Insights in the Azure Portal:
1. Navigate to your Application Insights resource
2. View metrics, logs, and performance data
3. Set up alerts as needed

## Updating the Application

1. Make code changes locally
2. Rebuild and test: `dotnet run`
3. Build and push new image: `az acr build --registry myregistry --image az204-api:v1.1 .`
4. Restart the container:
```bash
az container restart \
  --resource-group myresourcegroup \
  --name az204-api-aci
```

Or redeploy with the new image tag in the container create command.

## Cleanup

```bash
# Delete the container instance
az container delete --resource-group myresourcegroup --name az204-api-aci

# Delete the container registry
az acr delete --resource-group myresourcegroup --name myregistry

# Delete the resource group (deletes everything)
az group delete --name myresourcegroup
```

## Troubleshooting

### Container not starting
```bash
# View container logs
az container logs \
  --resource-group myresourcegroup \
  --name az204-api-aci
```

### Authentication issues
```bash
# Verify ACR credentials
az acr credential show --name myregistry
```

### Connection timeout
- Ensure the NSG (if any) allows inbound traffic on port 8080
- Verify the container is in "Running" state
- Check Application Insights logs

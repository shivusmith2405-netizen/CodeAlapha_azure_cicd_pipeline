#!/usr/bin/env bash
# ==============================================================================
# Azure Infrastructure Provisioning Script (Bash / Cloud Shell / macOS / Linux)
# CodeAlpha Internship - Task 1: Azure CI/CD Pipeline
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# Configuration Variables (Customize as needed)
# ------------------------------------------------------------------------------
RESOURCE_GROUP="rg-codealpha-devops"
LOCATION="eastus"
# ACR names must be globally unique and alphanumeric only (3-50 chars)
RANDOM_SUFFIX=$(( RANDOM % 9000 + 1000 ))
ACR_NAME="codealphaacr${RANDOM_SUFFIX}"
APP_SERVICE_PLAN="asp-codealpha-linux"
APP_NAME="codealpha-webapp-${RANDOM_SUFFIX}"
IMAGE_NAME="codealpha-cicd-app"
SKU="B1" # Linux Basic Tier (supports custom containers)

echo "======================================================================"
echo "⚡ Starting Azure Infrastructure Provisioning for CodeAlpha DevOps Task"
echo "======================================================================"
echo "🔹 Resource Group      : ${RESOURCE_GROUP}"
echo "🔹 Region              : ${LOCATION}"
echo "🔹 Container Registry  : ${ACR_NAME}"
echo "🔹 App Service Plan    : ${APP_SERVICE_PLAN}"
echo "🔹 Web App Name        : ${APP_NAME}"
echo "🔹 Pricing Tier        : ${SKU} (Linux)"
echo "======================================================================"

# 1. Login Check
echo "==> Step 1: Checking Azure CLI Authentication..."
az account show > /dev/null 2>&1 || {
  echo "⚠️ Not logged in to Azure CLI. Running 'az login'..."
  az login
}
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
echo "✅ Logged in to Azure Subscription: ${SUBSCRIPTION_ID}"

# 2. Create Resource Group
echo "==> Step 2: Creating Resource Group '${RESOURCE_GROUP}'..."
az group create \
  --name "${RESOURCE_GROUP}" \
  --location "${LOCATION}" \
  --output table

# 3. Create Azure Container Registry (ACR)
echo "==> Step 3: Creating Azure Container Registry '${ACR_NAME}' (Basic SKU)..."
az acr create \
  --resource-group "${RESOURCE_GROUP}" \
  --name "${ACR_NAME}" \
  --sku Basic \
  --admin-enabled true \
  --output table

ACR_LOGIN_SERVER=$(az acr show --name "${ACR_NAME}" --query loginServer --output tsv)
ACR_USERNAME=$(az acr credential show --name "${ACR_NAME}" --query username --output tsv)
ACR_PASSWORD=$(az acr credential show --name "${ACR_NAME}" --query passwords[0].value --output tsv)
echo "✅ ACR Created: ${ACR_LOGIN_SERVER}"

# 4. Build and Push Initial Image to ACR using Azure Cloud Build (no local Docker required!)
echo "==> Step 4: Building initial container image directly in Azure ACR (az acr build)..."
az acr build \
  --registry "${ACR_NAME}" \
  --image "${IMAGE_NAME}:latest" \
  --image "${IMAGE_NAME}:v1.0.0" .

# 5. Create App Service Plan (Linux)
echo "==> Step 5: Creating Linux App Service Plan '${APP_SERVICE_PLAN}'..."
az appservice plan create \
  --name "${APP_SERVICE_PLAN}" \
  --resource-group "${RESOURCE_GROUP}" \
  --is-linux \
  --sku "${SKU}" \
  --output table

# 6. Create Web App for Containers
echo "==> Step 6: Creating Azure Web App '${APP_NAME}' using ACR container..."
az webapp create \
  --resource-group "${RESOURCE_GROUP}" \
  --plan "${APP_SERVICE_PLAN}" \
  --name "${APP_NAME}" \
  --deployment-container-image-name "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest" \
  --output table

# 7. Configure Web App Container Registry Credentials & Settings
echo "==> Step 7: Configuring App Service Container Settings & Port..."
az webapp config container set \
  --name "${APP_NAME}" \
  --resource-group "${RESOURCE_GROUP}" \
  --docker-custom-image-name "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest" \
  --docker-registry-server-url "https://${ACR_LOGIN_SERVER}" \
  --docker-registry-server-user "${ACR_USERNAME}" \
  --docker-registry-server-password "${ACR_PASSWORD}" \
  --output table

# Configure Port and App Settings
az webapp config appsettings set \
  --resource-group "${RESOURCE_GROUP}" \
  --name "${APP_NAME}" \
  --settings \
    WEBSITES_PORT=8080 \
    NODE_ENV=production \
    APP_VERSION="1.0.0" \
    REGION_NAME="${LOCATION}" \
  --output table

# 8. Enable App Service Continuous Deployment Webhook & Container Logging
echo "==> Step 8: Enabling Continuous Logging & Webhook Trigger..."
az webapp log config \
  --name "${APP_NAME}" \
  --resource-group "${RESOURCE_GROUP}" \
  --docker-container-logging filesystem

# Retrieve Web App Hostname
WEBAPP_URL="https://${APP_NAME}.azurewebsites.net"

echo "======================================================================"
echo "🎉 Azure Infrastructure Provisioning Complete!"
echo "======================================================================"
echo "🌐 Web App URL           : ${WEBAPP_URL}"
echo "🏥 Health Endpoint       : ${WEBAPP_URL}/health"
echo "📦 ACR Login Server      : ${ACR_LOGIN_SERVER}"
echo "👤 ACR Username          : ${ACR_USERNAME}"
echo "🔑 ACR Password          : ${ACR_PASSWORD}"
echo "----------------------------------------------------------------------"
echo "👉 Use these details in your Azure DevOps Service Connections:"
echo "   - acrName             : ${ACR_NAME}"
echo "   - containerRegistry   : ${ACR_LOGIN_SERVER}"
echo "   - imageRepository     : ${IMAGE_NAME}"
echo "   - webAppName          : ${APP_NAME}"
echo "======================================================================"

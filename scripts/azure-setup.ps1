# ==============================================================================
# Azure Infrastructure Provisioning Script (PowerShell for Windows)
# CodeAlpha Internship - Task 1: Azure CI/CD Pipeline
# ==============================================================================

[CmdletBinding()]
param(
    [string]$ResourceGroup = "rg-codealpha-devops",
    [string]$Location = "eastus",
    [string]$Sku = "B1"
)

$ErrorActionPreference = "Stop"

# Generate random suffix for unique global DNS names
$RandomSuffix = Get-Random -Minimum 1000 -Maximum 9999
$AcrName = "codealphaacr$RandomSuffix"
$AppServicePlan = "asp-codealpha-linux"
$AppName = "codealpha-webapp-$RandomSuffix"
$ImageName = "codealpha-cicd-app"

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "⚡ Starting Azure Infrastructure Provisioning for CodeAlpha DevOps Task" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "🔹 Resource Group      : $ResourceGroup" -ForegroundColor Yellow
Write-Host "🔹 Region              : $Location" -ForegroundColor Yellow
Write-Host "🔹 Container Registry  : $AcrName" -ForegroundColor Yellow
Write-Host "🔹 App Service Plan    : $AppServicePlan" -ForegroundColor Yellow
Write-Host "🔹 Web App Name        : $AppName" -ForegroundColor Yellow
Write-Host "🔹 Pricing Tier        : $Sku (Linux)" -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Cyan

# 1. Login Verification
Write-Host "==> Step 1: Checking Azure CLI Authentication..." -ForegroundColor Green
try {
    $account = az account show --output json | ConvertFrom-Json
    Write-Host "✅ Logged in to Azure Subscription: $($account.id) ($($account.name))" -ForegroundColor Green
} catch {
    Write-Host "⚠️ Not logged in to Azure CLI. Running 'az login'..." -ForegroundColor Yellow
    az login
}

# 2. Create Resource Group
Write-Host "==> Step 2: Creating Resource Group '$ResourceGroup' in '$Location'..." -ForegroundColor Green
az group create --name $ResourceGroup --location $Location --output table

# 3. Create Azure Container Registry (ACR)
Write-Host "==> Step 3: Creating Azure Container Registry '$AcrName' (Basic SKU)..." -ForegroundColor Green
az acr create `
    --resource-group $ResourceGroup `
    --name $AcrName `
    --sku Basic `
    --admin-enabled true `
    --output table

$AcrLoginServer = az acr show --name $AcrName --query loginServer --output tsv
$AcrUsername = az acr credential show --name $AcrName --query username --output tsv
$AcrPassword = az acr credential show --name $AcrName --query passwords[0].value --output tsv

Write-Host "✅ ACR Created: $AcrLoginServer" -ForegroundColor Green

# 4. Build and Push Initial Image to ACR using Azure Cloud Build
Write-Host "==> Step 4: Building initial container image in Azure ACR (az acr build)..." -ForegroundColor Green
az acr build `
    --registry $AcrName `
    --image "$($ImageName):latest" `
    --image "$($ImageName):v1.0.0" .

# 5. Create App Service Plan (Linux)
Write-Host "==> Step 5: Creating Linux App Service Plan '$AppServicePlan'..." -ForegroundColor Green
az appservice plan create `
    --name $AppServicePlan `
    --resource-group $ResourceGroup `
    --is-linux `
    --sku $Sku `
    --output table

# 6. Create Web App for Containers
Write-Host "==> Step 6: Creating Azure Web App '$AppName' with ACR container..." -ForegroundColor Green
az webapp create `
    --resource-group $ResourceGroup `
    --plan $AppServicePlan `
    --name $AppName `
    --deployment-container-image-name "$AcrLoginServer/${ImageName}:latest" `
    --output table

# 7. Configure Web App Container Credentials & Settings
Write-Host "==> Step 7: Configuring App Service Container Settings & Port..." -ForegroundColor Green
az webapp config container set `
    --name $AppName `
    --resource-group $ResourceGroup `
    --docker-custom-image-name "$AcrLoginServer/${ImageName}:latest" `
    --docker-registry-server-url "https://$AcrLoginServer" `
    --docker-registry-server-user $AcrUsername `
    --docker-registry-server-password $AcrPassword `
    --output table

az webapp config appsettings set `
    --resource-group $ResourceGroup `
    --name $AppName `
    --settings `
        WEBSITES_PORT=8080 `
        NODE_ENV=production `
        APP_VERSION="1.0.0" `
        REGION_NAME="$Location" `
    --output table

# 8. Enable Container Logging
Write-Host "==> Step 8: Enabling Container Logging..." -ForegroundColor Green
az webapp log config `
    --name $AppName `
    --resource-group $ResourceGroup `
    --docker-container-logging filesystem

$WebAppUrl = "https://$AppName.azurewebsites.net"

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "🎉 Azure Infrastructure Provisioning Complete!" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "🌐 Web App URL           : $WebAppUrl" -ForegroundColor Yellow
Write-Host "🏥 Health Endpoint       : $WebAppUrl/health" -ForegroundColor Yellow
Write-Host "📦 ACR Login Server      : $AcrLoginServer" -ForegroundColor Yellow
Write-Host "👤 ACR Username          : $AcrUsername" -ForegroundColor Yellow
Write-Host "🔑 ACR Password          : $AcrPassword" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------------" -ForegroundColor Cyan
Write-Host "👉 Update azure-pipelines.yml variables with:" -ForegroundColor White
Write-Host "   - acrName             : $AcrName" -ForegroundColor White
Write-Host "   - containerRegistry   : $AcrLoginServer" -ForegroundColor White
Write-Host "   - imageRepository     : $ImageName" -ForegroundColor White
Write-Host "   - webAppName          : $AppName" -ForegroundColor White
Write-Host "======================================================================" -ForegroundColor Cyan

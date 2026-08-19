# ==============================================================================
# Azure Resource Teardown Script (PowerShell for Windows)
# Safely deletes all created Azure resources to avoid unwanted charges
# ==============================================================================

[CmdletBinding()]
param(
    [string]$ResourceGroup = "rg-codealpha-devops"
)

Write-Host "⚠️ WARNING: This will permanently delete the Resource Group '$ResourceGroup' and all its contents (ACR, App Service, Plans)." -ForegroundColor Yellow
$confirmation = Read-Host "Are you sure you want to proceed? (y/N)"

if ($confirmation -eq 'y' -or $confirmation -eq 'Y') {
    Write-Host "==> Deleting resource group '$ResourceGroup' in the background..." -ForegroundColor Green
    az group delete --name $ResourceGroup --yes --no-wait
    Write-Host "✅ Deletion initiated successfully." -ForegroundColor Green
} else {
    Write-Host "❌ Teardown aborted." -ForegroundColor Red
}

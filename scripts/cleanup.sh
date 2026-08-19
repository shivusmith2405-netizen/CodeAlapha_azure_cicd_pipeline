#!/usr/bin/env bash
# ==============================================================================
# Azure Resource Teardown Script
# Safely deletes all created Azure resources to avoid unwanted charges
# ==============================================================================

RESOURCE_GROUP="rg-codealpha-devops"

echo "⚠️ WARNING: This will permanently delete the Resource Group '${RESOURCE_GROUP}' and all its contents (ACR, App Service, Plans)."
read -p "Are you sure you want to proceed? (y/N): " confirm

if [[ "$confirm" =~ ^[Yy]$ ]]; then
  echo "==> Deleting resource group '${RESOURCE_GROUP}' in the background..."
  az group delete --name "${RESOURCE_GROUP}" --yes --no-wait
  echo "✅ Deletion initiated successfully."
else
  echo "❌ Teardown aborted."
fi

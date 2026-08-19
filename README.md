# CodeAlpha DevOps Internship - Task 1: Azure CI/CD Pipeline
## Project Title: `CodeAlpha_Azure_CICD_Pipeline`

[![Azure Pipelines](https://img.shields.io/badge/Azure_Pipelines-CI%2FCD-0078D4?logo=azure-devops&logoColor=white)](https://azure.microsoft.com/en-us/products/devops/pipelines/)
[![Docker](https://img.shields.io/badge/Docker-Containerized-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Azure Container Registry](https://img.shields.io/badge/Azure_ACR-Registry-0078D4?logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/en-us/products/container-registry/)
[![Azure App Service](https://img.shields.io/badge/Azure_App_Service-Production-0078D4?logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/en-us/products/app-service/)
[![Node.js](https://img.shields.io/badge/Node.js-20.x-339933?logo=node.js&logoColor=white)](https://nodejs.org/)
[![Jest Tests](https://img.shields.io/badge/Tests-Jest%20Passed-C21325?logo=jest&logoColor=white)](https://jestjs.io/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📌 Project Overview

This repository contains the complete implementation of **Task 1: CI/CD Pipeline using Azure** for the **CodeAlpha DevOps Internship**.

The project implements a modern, enterprise-grade Continuous Integration and Continuous Deployment (CI/CD) automation pipeline using **Azure DevOps Pipelines**, **Docker**, **Azure Container Registry (ACR)**, and **Azure App Service (Web App for Containers)**. 

Every commit pushed to the `main` branch triggers an automated multi-stage pipeline that tests the application, builds a production-ready container image, pushes it to ACR, and deploys it with zero downtime to Azure App Service.

---

## 🏗️ Architecture & Deployment Flow

```mermaid
flowchart TD
    subgraph Developer_Workspace["💻 Developer Workspace"]
        DEV["👨‍💻 Developer Push"] -->|git push origin main| REPO["📦 GitHub / Azure Repos"]
    end

    subgraph Azure_Pipelines["⚙️ Azure DevOps CI/CD Pipeline"]
        REPO -->|Webhook Trigger| STAGE1["🧪 Stage 1: Test & Validate<br/>- Node.js 20.x<br/>- npm ci<br/>- Jest Unit & Integration Tests"]
        STAGE1 -->|On Success| STAGE2["🐳 Stage 2: ACR Build & Push<br/>- Docker Multi-Stage Build<br/>- Tag with $(Build.BuildId) & latest<br/>- Push to Azure Container Registry"]
        STAGE2 -->|On Success| STAGE3["🚀 Stage 3: Continuous Deployment<br/>- AzureWebAppContainer Task<br/>- Zero-Downtime Container Swap<br/>- Post-Deploy Health Check Probe"]
    end

    subgraph Azure_Cloud["☁️ Microsoft Azure Cloud Infrastructure"]
        STAGE2 -.->|Pushes Image| ACR["🗄️ Azure Container Registry (ACR)<br/>codealphaacrXXXX.azurecr.io"]
        STAGE3 -->|Deploys to| APP["🌐 Azure App Service (Linux)<br/>Web App for Containers"]
        ACR -->|Pulls Image| APP
    end

    subgraph Observability["📊 Monitoring & Health"]
        APP -->|Real-Time Telemetry| DASH["📈 Live DevOps Dashboard<br/>/health | /api/info | /api/metrics"]
        APP -->|Streaming Logs| LOGS["📝 Azure Log Stream & Diagnostics"]
    end

    classDef azure fill:#0078d4,stroke:#005a9e,color:#ffffff;
    classDef dev fill:#1f2937,stroke:#374151,color:#f3f4f6;
    classDef stage fill:#111827,stroke:#0078d4,color:#ffffff;
    class ACR,APP azure;
    class DEV,REPO dev;
    class STAGE1,STAGE2,STAGE3 stage;
```

---

## ✨ Key Features & Task Objectives

| Objective | Implementation Details | Status |
| :--- | :--- | :---: |
| **Automated CI/CD** | Multi-stage `azure-pipelines.yml` triggering on `main` branch with test, build, and deploy phases | ✅ **Complete** |
| **Application Layer** | Lightweight Node.js Express web application with interactive DevOps dashboard & health probes | ✅ **Complete** |
| **Automated Testing** | Jest unit and integration tests covering all REST endpoints (`/health`, `/api/info`, `/api/metrics`) | ✅ **Complete** |
| **Containerization** | Production multi-stage `Dockerfile` with non-root security user (`node`), caching layers, and `HEALTHCHECK` | ✅ **Complete** |
| **Azure Container Registry** | Private ACR integration storing tagged container builds (`$(Build.BuildId)` and `latest`) | ✅ **Complete** |
| **Azure App Service** | Auto-deployment to Linux Web App for Containers with environment configuration | ✅ **Complete** |
| **Monitoring & Telemetry** | Container logs, memory/CPU statistics, live health checks, and App Service Log Stream | ✅ **Complete** |
| **Bonus GitHub Actions** | Alternative workflow `.github/workflows/azure-cicd.yml` for flexibility | ✅ **Complete** |

---

## 📁 Repository Structure

```
CodeAlpha_Azure_CICD_Pipeline/
├── .github/
│   └── workflows/
│       └── azure-cicd.yml             # Alternative GitHub Actions CI/CD workflow
├── azure-pipelines.yml                 # Main Azure DevOps multi-stage CI/CD pipeline
├── Dockerfile                         # Production multi-stage Docker container specification
├── .dockerignore                      # Docker build exclusions
├── .gitignore                         # Git repository exclusions
├── package.json                       # Dependencies, metadata, and scripts
├── package-lock.json                  # Deterministic dependency lockfile
├── server.js                          # Production server entry point & graceful shutdown
├── src/
│   ├── app.js                         # Express routing, security headers (Helmet), & APIs
│   └── public/                        # Responsive Frontend DevOps Dashboard UI
│       ├── index.html                 # Interactive dashboard UI
│       ├── css/style.css              # Modern Cyber/Azure themed design
│       └── js/main.js                 # Real-time metrics polling & API inspector
├── tests/
│   └── app.test.js                    # Jest unit and integration test suite
├── scripts/
│   ├── azure-setup.sh                 # Bash script for Azure CLI automated provisioning
│   ├── azure-setup.ps1                # PowerShell script for Azure CLI automated provisioning
│   └── cleanup.sh                     # Teardown script to safely destroy Azure resources
└── README.md                          # Comprehensive project documentation
```

---

## 🚀 Quick Start: Local Development

### 1. Prerequisites
- **Node.js**: v18.x or v20.x installed
- **Docker**: Docker Desktop (optional, for local container testing)
- **Azure CLI**: Installed and authenticated (`az login`)

### 2. Install Dependencies & Run Tests
```bash
# Clone the repository
git clone https://github.com/shivusmith2405-netizen/CodeAlapha_azure_cicd_pipeline.git
cd CodeAlapha_azure_cicd_pipeline

# Install dependencies
npm install

# Run automated unit & integration test suite
npm test
```

### 3. Start Local Server
```bash
npm start
# or for live-reload development:
npm run dev
```
Open your browser at **`http://localhost:8080`** to view the live DevOps Dashboard.

### 4. Test Docker Container Locally
```bash
# Build Docker image
docker build -t codealpha-azure-cicd:v1.0.0 .

# Run container on port 8080
docker run -d -p 8080:8080 --name devops-app codealpha-azure-cicd:v1.0.0

# Verify container health
docker ps
curl http://localhost:8080/health
```

---

## ☁️ Step-by-Step Azure Cloud Infrastructure Setup

You can set up all required Azure cloud resources automatically using the provided scripts, or by executing the step-by-step Azure CLI commands below.

### Option A: Automated Script (Recommended)

**On Windows (PowerShell):**
```powershell
.\scripts\azure-setup.ps1
```

**On Linux / macOS / Azure Cloud Shell (Bash):**
```bash
chmod +x scripts/azure-setup.sh
./scripts/azure-setup.sh
```

---

### Option B: Manual Azure CLI Step-by-Step Commands

#### Step 1: Login and Set Subscription
```bash
az login
az account set --subscription "<Your-Subscription-ID-or-Name>"
```

#### Step 2: Define Configuration Variables
```bash
RESOURCE_GROUP="rg-codealpha-devops"
LOCATION="eastus"
ACR_NAME="codealphaacr$RANDOM"
APP_SERVICE_PLAN="asp-codealpha-linux"
APP_NAME="codealpha-webapp-$RANDOM"
IMAGE_NAME="codealpha-cicd-app"
```

#### Step 3: Create Resource Group
```bash
az group create \
  --name $RESOURCE_GROUP \
  --location $LOCATION
```

#### Step 4: Create Azure Container Registry (ACR)
```bash
az acr create \
  --resource-group $RESOURCE_GROUP \
  --name $ACR_NAME \
  --sku Basic \
  --admin-enabled true
```

#### Step 5: Build and Push Initial Image to ACR
> *Tip: `az acr build` packages the code and builds the Docker image directly inside Azure Cloud without requiring a local Docker daemon!*
```bash
az acr build \
  --registry $ACR_NAME \
  --image ${IMAGE_NAME}:latest \
  --image ${IMAGE_NAME}:v1.0.0 .
```

#### Step 6: Create Linux App Service Plan
```bash
az appservice plan create \
  --name $APP_SERVICE_PLAN \
  --resource-group $RESOURCE_GROUP \
  --is-linux \
  --sku B1
```

#### Step 7: Create Web App for Containers
```bash
# Retrieve ACR Credentials
ACR_LOGIN_SERVER=$(az acr show --name $ACR_NAME --query loginServer -o tsv)
ACR_USERNAME=$(az acr credential show --name $ACR_NAME --query username -o tsv)
ACR_PASSWORD=$(az acr credential show --name $ACR_NAME --query "passwords[0].value" -o tsv)

# Create Web App pointing to ACR image
az webapp create \
  --resource-group $RESOURCE_GROUP \
  --plan $APP_SERVICE_PLAN \
  --name $APP_NAME \
  --deployment-container-image-name "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest"

# Configure ACR credentials on Web App
az webapp config container set \
  --name $APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --docker-custom-image-name "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest" \
  --docker-registry-server-url "https://${ACR_LOGIN_SERVER}" \
  --docker-registry-server-user $ACR_USERNAME \
  --docker-registry-server-password $ACR_PASSWORD

# Configure App Settings & Port
az webapp config appsettings set \
  --resource-group $RESOURCE_GROUP \
  --name $APP_NAME \
  --settings \
    WEBSITES_PORT=8080 \
    NODE_ENV=production \
    APP_VERSION="1.0.0"
```

#### Step 8: Enable Live Container Logging
```bash
az webapp log config \
  --name $APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --docker-container-logging filesystem
```

---

## 🔧 Configuring Azure DevOps CI/CD Pipeline

Follow these steps to connect your repository with Azure Pipelines:

### 1. Create Azure DevOps Project
1. Navigate to [dev.azure.com](https://dev.azure.com) and sign in.
2. Click **New Project** &rarr; Name: `CodeAlpha_Azure_CICD_Pipeline` &rarr; Visibility: **Public** or **Private**.

### 2. Configure Service Connections
1. Go to **Project Settings** (bottom left) &rarr; **Service Connections** &rarr; **New Service Connection**.
2. **Azure Resource Manager (ARM)**:
   - Select **Azure Resource Manager** &rarr; **Service Principal (automatic)** &rarr; Scope: **Subscription** or **Resource Group (`rg-codealpha-devops`)**.
   - Connection Name: `Azure-ARM-Service-Connection`.
3. **Docker Registry (ACR)**:
   - Select **Docker Registry** &rarr; **Azure Container Registry**.
   - Select your Subscription & ACR (`codealphaacrXXXX`).
   - Connection Name: `ACR-Docker-Registry-Connection`.

### 3. Update Pipeline Variables in `azure-pipelines.yml`
Ensure the variables at the top of [`azure-pipelines.yml`](azure-pipelines.yml) match your Azure names:
```yaml
variables:
  azureSubscriptionConnection: 'Azure-ARM-Service-Connection'
  dockerRegistryServiceConnection: 'ACR-Docker-Registry-Connection'
  acrName: '<your-acr-name>'
  containerRegistry: '<your-acr-name>.azurecr.io'
  imageRepository: 'codealpha-cicd-app'
  webAppName: '<your-webapp-name>'
```

### 4. Create and Run Pipeline
1. In Azure DevOps, go to **Pipelines** &rarr; **New Pipeline**.
2. Select **GitHub** (or **Azure Repos Git**) and choose your repository.
3. Select **Existing Azure Pipelines YAML file** &rarr; Path: `/azure-pipelines.yml`.
4. Click **Run**.
5. Observe each stage execute:
   - 🟢 **Stage 1: Test & Validate** (Runs Jest test suite)
   - 🟢 **Stage 2: Build & Push to ACR** (Builds Docker image & pushes to registry)
   - 🟢 **Stage 3: Deploy to Azure App Service** (Deploys updated container live)

---

## 📊 Pipeline Monitoring & Observability

### 1. Azure Pipelines Execution Logs
- View detailed step-by-step logs, test results, and execution timings in the Azure DevOps portal under **Pipelines &rarr; Runs**.

### 2. Azure App Service Live Log Stream
Stream live container logs directly in your terminal:
```bash
az webapp log tail --name $APP_NAME --resource-group $RESOURCE_GROUP
```
Or in the Azure Portal:
- Navigate to **App Services** &rarr; Select your Web App &rarr; **Monitoring** &rarr; **Log stream**.

### 3. Real-Time Application Health Probes
The application exposes dedicated monitoring endpoints:
- `GET /health`: JSON response with memory metrics, uptime, and service status.
- `GET /api/info`: Detailed runtime telemetry, platform metadata, and pipeline stage statuses.
- `GET /api/metrics`: Live heap usage, CPU counts, and system metrics.

---

## 📹 Video Presentation & LinkedIn Submission Guide

As specified in the **CodeAlpha Internship Guidelines**, participants must post a video explanation on LinkedIn tagging **@CodeAlpha**. Here is a structured script to follow:

### 🎙️ 2-Minute Video Recording Script

```
1. Introduction (0:00 - 0:25)
   "Hello everyone! In this video, I'm presenting Task 1 of my DevOps Internship at CodeAlpha: 
    Building an Automated CI/CD Pipeline using Microsoft Azure, Docker, and Azure App Service."

2. Architecture & Pipeline Explanation (0:25 - 1:00)
   "Here is the architecture:
    - We have a Node.js Express application containerized with a production multi-stage Dockerfile.
    - Whenever a commit is made to the 'main' branch, our Azure DevOps Pipeline is triggered.
    - Stage 1 installs dependencies and runs automated unit and integration tests using Jest.
    - Stage 2 builds the Docker container and pushes it with unique build tags to Azure Container Registry.
    - Stage 3 automatically deploys the image to Azure App Service for Linux Containers with zero downtime."

3. Live Demo (1:00 - 1:40)
   "Let's look at the pipeline in action:
    [Show Azure DevOps Pipeline run with all 3 green stages]
    Now let's visit our live web application on Azure:
    [Show web app URL https://<your-app>.azurewebsites.net and click 'Run Health Probe']
    As we can see, the container telemetry, system metrics, and health probes are active."

4. Conclusion & Acknowledgement (1:40 - 2:00)
   "This project gave me valuable hands-on experience in cloud automation, container security, 
    and CI/CD best practices using Azure tools. Thank you CodeAlpha for this opportunity! 
    The GitHub repository link is in the caption below."
```

### 📱 LinkedIn Post Caption Template
```
🚀 Excited to share my Task 1 DevOps project for the @CodeAlpha Internship!

Project Title: Automated Azure CI/CD Pipeline (CodeAlpha_Azure_CICD_Pipeline) ☁️🐳

Key Highlights:
✅ Built a containerized Node.js application with health monitoring and telemetry
✅ Multi-stage production Dockerfile with non-root security compliance
✅ Automated CI/CD with Azure Pipelines triggering on Git commits
✅ Container storage using Azure Container Registry (ACR)
✅ Zero-downtime continuous deployment to Azure App Service (Web App for Containers)
✅ Automated infrastructure provisioning via Azure CLI

🔗 GitHub Repository: https://github.com/shivusmith2405-netizen/CodeAlapha_azure_cicd_pipeline

#DevOps #Azure #AzureDevOps #Docker #CICD #CloudComputing #CodeAlpha #Internship #Nodejs #ContinuousIntegration #ContinuousDeployment
```

---

## 🧹 Cost Management & Teardown

To avoid incurring cloud charges after completing your project demo and submission:

```bash
# Delete all resources in one command
az group delete --name "rg-codealpha-devops" --yes --no-wait
```
Or run the cleanup script:
```bash
./scripts/cleanup.sh
```

---

## 📜 License & Acknowledgments

- **Internship**: CodeAlpha DevOps Internship
- **Author**: CodeAlpha Intern
- **License**: [MIT License](LICENSE)

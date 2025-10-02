# Azure Enterprise Infrastructure Setup with Terraform

## Overview
This repository provides an enterprise-grade Azure infrastructure setup using Terraform and Azure DevOps, following DevSecOps best practices and Microsoft's Cloud Adoption Framework (CAF).

## Architecture
![Azure Infrastructure Architecture](docs/images/architecture.png)

### Key Components
1. **Foundation Layer**
   - Resource Groups
   - Virtual Networks & Subnets
   - Network Security Groups
   - Azure Key Vault
   - Log Analytics Workspace

2. **Compute Layer**
   - App Service Plans
   - App Services (Web Apps)
   - Container Registry (ACR)
   - Azure Kubernetes Service (Optional)

3. **Data Layer**
   - Azure SQL Database
   - Storage Accounts
   - Redis Cache
   - Cosmos DB (Optional)

4. **Security Layer**
   - Azure AD Integration
   - Managed Identities
   - Private Endpoints
   - Application Gateway
   - Web Application Firewall

## Prerequisites

1. **Azure Requirements**
   - Azure Subscription with Owner/Contributor access
   - Azure AD permissions for creating Service Principals
   - Azure CLI installed and configured

2. **DevOps Tools**
   - Azure DevOps Project
   - Service Connection with appropriate permissions
   - Terraform (>= 1.0.0)
   - Git

## Repository Structure
```
├── bootstrap/                  # Backend state setup
│   ├── main.tf                # State storage account and Key Vault
│   ├── variables.tf           # Bootstrap variables
│   └── outputs.tf             # Bootstrap outputs
│
├── modules/                    # Reusable Terraform modules
│   ├── networking/            # VNet, Subnets, NSGs
│   ├── compute/              # App Services, ACR
│   ├── database/             # SQL, Redis, CosmosDB
│   └── security/             # Key Vault, WAF
│
├── environments/              # Environment-specific configs
│   ├── dev/
│   ├── test/
│   └── prod/
│
├── scripts/                   # Utility scripts
│   ├── init-backend.sh       # Backend initialization
│   └── validate-infra.sh     # Infrastructure validation
│
├── docs/                      # Documentation
│   ├── images/               # Architecture diagrams
│   ├── setup-guide.md        # Detailed setup instructions
│   └── best-practices.md     # Best practices guide
│
└── azure-pipelines/          # CI/CD Pipeline definitions
    ├── dev-pipeline.yml
    ├── test-pipeline.yml
    └── prod-pipeline.yml
```

## Setup Instructions

### 1. Bootstrap Backend State
```bash
cd bootstrap
terraform init
terraform plan
terraform apply
```

### 2. Configure Environments
1. Copy environment template:
```bash
cp -r environments/template environments/dev
```

2. Update variables in `environments/dev/terraform.tfvars`

### 3. Deploy Infrastructure
```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

## Security Features

1. **Network Security**
   - Network isolation via NSGs
   - Private Endpoints for PaaS services
   - Web Application Firewall protection
   - SSL/TLS encryption

2. **Identity & Access**
   - Azure AD integration
   - Managed Identities for services
   - RBAC implementation
   - Key Vault for secrets

3. **Monitoring & Compliance**
   - Azure Monitor integration
   - Log Analytics for centralized logging
   - Diagnostic settings enabled
   - Azure Policy enforcement

## Best Practices

1. **Resource Naming**
```hcl
locals {
  resource_prefix = "${var.environment}-${var.project}"
  common_tags = {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "Terraform"
  }
}
```

2. **Network Design**
   - Hub-spoke topology
   - Separate subnets for each service type
   - Network security groups at subnet level
   - Service endpoints for PaaS services

3. **Cost Management**
   - Resource tagging strategy
   - Right-sized resources per environment
   - Auto-shutdown for non-prod environments
   - Budget alerts configuration

## Contributing
1. Create a feature branch
2. Make your changes
3. Submit a pull request
4. Ensure pipeline checks pass

## Troubleshooting

### Common Issues
1. **State Lock Issues**
   ```bash
   terraform force-unlock <LOCK_ID>
   ```

2. **Authentication Errors**
   - Check service principal permissions
   - Verify Azure CLI login
   - Check Key Vault access policies

### Logging
- Enable debug logging:
  ```bash
  export TF_LOG=DEBUG
  ```

## Support
- Create an issue for bugs
- Submit feature requests via issues
- Check documentation in /docs

## License
MIT License - See LICENSE file

# Visual Architecture and Flow Diagrams

## Overall Infrastructure Flow
```mermaid
graph TB
    %% Infrastructure Layers
    subgraph Layers[Infrastructure Layers]
        Foundation(Foundation Layer<br/>Networking, IAM, Security)
        Compute(Compute Layer<br/>AKS, App Services)
        Data(Data Layer<br/>Databases, Storage)
        Security(Security Layer<br/>Key Vault, WAF)
        Monitor(Monitoring Layer<br/>Log Analytics, Metrics)
    end

    %% Access Control Layer
    subgraph Access[Access Control]
        AD(Azure AD)
        RBAC(RBAC)
        MI(Managed Identities)
    end

    %% Connections
    Foundation --> Compute
    Foundation --> Data
    Foundation --> Security
    Compute --> Monitor
    Data --> Monitor
    Security --> Monitor
    
    %% Access Control Flow
    AD --> RBAC
    RBAC --> MI
    MI --> Compute
    MI --> Data
    MI --> Security

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef layer fill:#e1f3fe,stroke:#333,stroke-width:2px;
    classDef security fill:#fde1e1,stroke:#333,stroke-width:2px;
    class Foundation,Compute,Data,Security,Monitor layer;
    class AD,RBAC,MI security;
```

## Networking Architecture
```mermaid
graph LR
    %% Network components
    subgraph Hub[Hub Network]
        FW(Azure Firewall)
        VNET1(Hub VNet)
        BAS(Bastion Host)
    end

    subgraph Apps[Spoke - Applications]
        VNET2(App VNet)
        AKS(AKS Cluster)
        APP(App Services)
    end

    subgraph Data[Spoke - Data]
        VNET3(Data VNet)
        SQL(Azure SQL)
        COSMOS(CosmosDB)
    end

    %% Internet connectivity
    Internet((Internet))
    
    %% Network flows
    Internet --> FW
    FW --> VNET1
    VNET1 --> VNET2
    VNET1 --> VNET3
    BAS --> VNET2
    BAS --> VNET3
    
    %% Internal connections
    VNET2 --> AKS
    VNET2 --> APP
    VNET3 --> SQL
    VNET3 --> COSMOS

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef network fill:#e1f3fe,stroke:#333,stroke-width:2px;
    classDef security fill:#fde1e1,stroke:#333,stroke-width:2px;
    classDef data fill:#e1fde1,stroke:#333,stroke-width:2px;
    class VNET1,VNET2,VNET3 network;
    class FW,BAS security;
    class SQL,COSMOS data;
```

## Deployment Flow
```mermaid
sequenceDiagram
    participant Dev as Developer
    participant GH as GitHub
    participant ADO as Azure DevOps
    participant TF as Terraform
    participant Az as Azure

    autonumber
    
    rect rgb(240, 240, 240)
        Note over Dev,GH: Code Changes
        Dev->>+GH: Push Code Changes
        GH-->>-ADO: Trigger Pipeline
    end

    rect rgb(230, 245, 255)
        Note over ADO,TF: Terraform Operations
        ADO->>+TF: Initialize
        TF->>Az: Fetch Current State
        TF->>Az: Generate Plan
        TF-->>-ADO: Return Plan
    end

    rect rgb(255, 240, 240)
        Note over ADO,Dev: Approval Process
        ADO->>Dev: Request Approval
        Dev->>ADO: Review & Approve
    end

    rect rgb(240, 255, 240)
        Note over ADO,Az: Deployment
        ADO->>+TF: Apply Changes
        TF->>Az: Deploy Resources
        Az-->>TF: Deployment Status
        TF-->>-ADO: Completion Status
    end

    ADO->>Dev: Deployment Notification
```

## Security Flow
```mermaid
graph TB
    %% Identity & Access Management
    subgraph IAM[Identity & Access]
        direction TB
        AD(Azure AD)
        SP(Service Principal)
        MI(Managed Identity)
    end

    %% Network Security
    subgraph NET[Network Security]
        direction TB
        WAF(Web Application Firewall)
        NSG(Network Security Groups)
        PE(Private Endpoints)
    end

    %% Data Security
    subgraph DATA[Data Security]
        direction TB
        KV(Key Vault)
        CMK(Customer Managed Keys)
        ENC(Encryption at Rest)
    end

    %% Connections
    AD --> SP & MI
    SP & MI --> KV
    KV --> CMK --> ENC
    WAF --> NSG --> PE

    %% Cross-connections
    MI --> PE
    SP --> NSG

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef identity fill:#e1f3fe,stroke:#333,stroke-width:2px;
    classDef network fill:#fde1e1,stroke:#333,stroke-width:2px;
    classDef data fill:#e1fde1,stroke:#333,stroke-width:2px;
    class AD,SP,MI identity;
    class WAF,NSG,PE network;
    class KV,CMK,ENC data;
```

## Monitoring and Logging Flow
```mermaid
graph LR
    %% Resource Layer
    subgraph RES[Azure Resources]
        direction TB
        AKS(AKS Clusters)
        APP(App Services)
        DB(Databases)
        style AKS fill:#e1f3fe
        style APP fill:#e1f3fe
        style DB fill:#e1f3fe
    end

    %% Monitoring Layer
    subgraph MON[Monitoring Services]
        direction TB
        AM(Azure Monitor)
        LA(Log Analytics)
        AI(Application Insights)
        style AM fill:#fde1e1
        style LA fill:#fde1e1
        style AI fill:#fde1e1
    end

    %% Alert Layer
    subgraph ALT[Alerts & Actions]
        direction TB
        AA(Alert Rules)
        AG(Action Groups)
        ITSM(ITSM Integration)
        style AA fill:#e1fde1
        style AG fill:#e1fde1
        style ITSM fill:#e1fde1
    end

    %% Metrics Flow
    AKS -- Metrics --> AM
    AKS -- Logs --> LA
    APP -- Metrics --> AM
    APP -- Telemetry --> AI
    DB -- Metrics --> AM
    DB -- Logs --> LA

    %% Analysis Flow
    AM --> LA
    AM --> AI
    LA -- Analytics --> AA
    AI -- Insights --> AA

    %% Action Flow
    AA -- Triggers --> AG
    AG -- Notifies --> ITSM

    %% Custom Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px
    classDef resource fill:#e1f3fe,stroke:#333,stroke-width:2px
    classDef monitor fill:#fde1e1,stroke:#333,stroke-width:2px
    classDef alert fill:#e1fde1,stroke:#333,stroke-width:2px

    %% Subgraph Styling
    style RES fill:#f5f5f5,stroke:#333,stroke-width:2px
    style MON fill:#f5f5f5,stroke:#333,stroke-width:2px
    style ALT fill:#f5f5f5,stroke:#333,stroke-width:2px
```

## CI/CD Pipeline Flow
```mermaid
graph TB
    %% Source Control Stage
    subgraph SRC[Source Stage]
        direction LR
        GH(GitHub Repository)
        BR(Branch Protection)
        PR(Pull Request)
    end

    %% Build Stage
    subgraph BLD[Build Stage]
        direction LR
        TFV(Terraform Validate)
        TFFMT(Terraform Format)
        LINT(Linting Checks)
    end

    %% Test Stage
    subgraph TST[Test Stage]
        direction LR
        SEC(Security Scan)
        COST(Cost Estimation)
        PLAN(Terraform Plan)
    end

    %% Deploy Stage
    subgraph DEP[Deploy Stage]
        direction LR
        APP(Approval Gate)
        APPLY(Terraform Apply)
        POST(Post-Deploy Tests)
    end

    %% Stage Connections
    GH --> PR --> BR
    BR --> TFV --> TFFMT --> LINT
    LINT --> SEC --> COST --> PLAN
    PLAN --> APP --> APPLY --> POST

    %% Error Handling
    LINT -- Fail --> PR
    SEC -- Fail --> PR
    PLAN -- Fail --> PR
    POST -- Fail --> PR

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef source fill:#e1f3fe,stroke:#333,stroke-width:2px;
    classDef build fill:#fde1e1,stroke:#333,stroke-width:2px;
    classDef test fill:#e1fde1,stroke:#333,stroke-width:2px;
    classDef deploy fill:#fef3e1,stroke:#333,stroke-width:2px;
    class GH,BR,PR source;
    class TFV,TFFMT,LINT build;
    class SEC,COST,PLAN test;
    class APP,APPLY,POST deploy;
```
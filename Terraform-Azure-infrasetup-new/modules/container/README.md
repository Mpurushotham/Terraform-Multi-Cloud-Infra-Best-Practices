# Azure Container Module

This module provisions Azure Container Registry (ACR) and Azure Kubernetes Service (AKS) with enterprise-grade configurations and security best practices.

## Features

### Azure Container Registry (ACR)
- Premium SKU with geo-replication support
- Private endpoints for secure access
- Customer-managed keys for encryption
- Network rules for access control
- Trust and retention policies
- Integration with Azure AD

### Azure Kubernetes Service (AKS)
- Multi-node pool support
- Advanced networking with CNI
- Azure AD integration
- RBAC enabled
- Managed identities
- Auto-scaling configuration
- Private cluster option
- Maintenance windows
- Add-ons support (monitoring, policy, routing)

## Usage

```hcl
module "container" {
  source = "./modules/container"

  resource_group_name = "rg-prod-containers"
  location            = "eastus2"

  # ACR Configuration
  acr_config = {
    name                     = "acrprodregistry"
    sku                      = "Premium"
    admin_enabled            = false
    georeplication_locations = ["westus2", "eastus2"]
    public_network_access    = false
    network_rule_set = {
      default_action = "Deny"
      ip_rules       = ["YOUR_IP"]
    }
    encryption = {
      enabled            = true
      identity_client_id = "YOUR_IDENTITY_ID"
      key_vault_key_id   = "YOUR_KEY_ID"
    }
  }

  # AKS Configuration
  aks_config = {
    name                = "aks-prod-cluster"
    kubernetes_version  = "1.26.0"
    dns_prefix         = "aks-prod"
    private_cluster    = true

    default_node_pool = {
      name                = "system"
      node_count          = 3
      vm_size            = "Standard_DS2_v2"
      availability_zones  = ["1", "2", "3"]
      enable_auto_scaling = true
      min_count          = 3
      max_count          = 5
      max_pods           = 50
      os_disk_size_gb    = 128
      node_labels        = {
        "nodepool-type" = "system"
        "environment"   = "prod"
      }
      node_taints        = []
    }

    node_pools = {
      "app" = {
        name                = "app"
        node_count          = 3
        vm_size            = "Standard_DS3_v2"
        availability_zones  = ["1", "2", "3"]
        enable_auto_scaling = true
        min_count          = 3
        max_count          = 10
        max_pods           = 50
        os_disk_size_gb    = 128
        node_labels        = {
          "nodepool-type" = "app"
          "environment"   = "prod"
        }
        node_taints        = []
      }
    }

    network_profile = {
      network_plugin     = "azure"
      network_policy     = "calico"
      pod_cidr          = "10.244.0.0/16"
      service_cidr      = "10.0.0.0/16"
      dns_service_ip    = "10.0.0.10"
      docker_bridge_cidr = "172.17.0.1/16"
      outbound_type     = "userDefinedRouting"
    }

    identity_type           = "SystemAssigned"
    admin_group_object_ids = ["YOUR_ADMIN_GROUP_ID"]
    azure_rbac_enabled     = true

    addons = {
      aci_connector_linux    = false
      azure_policy          = true
      http_application_routing = false
      oms_agent            = true
      ingress_application_gateway = true
    }

    maintenance_window = {
      allowed = [
        {
          day   = "Sunday"
          hours = [2, 3, 4]
        }
      ]
      not_allowed = [
        {
          start = "2025-12-24T00:00:00Z"
          end   = "2025-12-25T23:59:59Z"
        }
      ]
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Required Providers

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=3.0.0"
    }
  }
}
```

## Security Considerations

1. **Network Security**
   - Private endpoints for ACR
   - Private AKS cluster option
   - Network policies enabled
   - Restricted network access

2. **Identity & Access**
   - Azure AD integration
   - RBAC enabled
   - Managed identities
   - Admin access via AD groups

3. **Data Protection**
   - Encryption at rest
   - Customer-managed keys
   - Regular security updates

## Best Practices

1. **High Availability**
   - Multi-zone deployment
   - Auto-scaling enabled
   - Geo-replication for ACR
   - Multiple node pools

2. **Monitoring**
   - OMS agent enabled
   - Diagnostic settings
   - Azure Monitor integration
   - Container insights

3. **Maintenance**
   - Scheduled maintenance windows
   - Automatic updates
   - Node image upgrades
   - Regular backups

## Notes

- Ensure proper network connectivity for private clusters
- Configure DNS zones for private endpoints
- Set up proper RBAC roles and assignments
- Monitor costs with premium SKUs
- Regular security audits recommended

## Architecture and Flow Diagrams

### Container Infrastructure Flow
```mermaid
graph TB
    %% Registry Components
    subgraph REG[Container Registry]
        direction TB
        ACR(Azure Container Registry)
        GEO(Geo-Replication)
        PE1(Private Endpoint)
        style ACR fill:#e1f3fe
        style GEO fill:#e1f3fe
        style PE1 fill:#e1f3fe
    end

    %% Kubernetes Components
    subgraph AKS[Kubernetes Service]
        direction TB
        CLUSTER(AKS Cluster)
        SYS(System Node Pool)
        APP(App Node Pool)
        PE2(Private Endpoint)
        style CLUSTER fill:#fde1e1
        style SYS fill:#fde1e1
        style APP fill:#fde1e1
        style PE2 fill:#fde1e1
    end

    %% Network Components
    subgraph NET[Network]
        direction TB
        VNET(Virtual Network)
        NSG(Network Security Group)
        UDR(User Defined Routes)
        style VNET fill:#e1fde1
        style NSG fill:#e1fde1
        style UDR fill:#e1fde1
    end

    %% Identity Components
    subgraph ID[Identity]
        direction TB
        MI(Managed Identity)
        RBAC(RBAC)
        AAD(Azure AD)
        style MI fill:#fef3e1
        style RBAC fill:#fef3e1
        style AAD fill:#fef3e1
    end

    %% Container Registry Flow
    ACR -- Replicate --> GEO
    ACR -- Secure Access --> PE1
    PE1 -- Connect --> VNET

    %% AKS Flow
    CLUSTER -- Manages --> SYS
    CLUSTER -- Manages --> APP
    CLUSTER -- Secure Access --> PE2
    PE2 -- Connect --> VNET

    %% Network Flow
    VNET -- Protected by --> NSG
    VNET -- Routed by --> UDR

    %% Identity Flow
    AAD -- Manages --> RBAC
    RBAC -- Assigns --> MI
    MI -- Authenticates --> CLUSTER
    MI -- Pulls Images --> ACR

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px
    classDef registry fill:#e1f3fe,stroke:#333,stroke-width:2px
    classDef kubernetes fill:#fde1e1,stroke:#333,stroke-width:2px
    classDef network fill:#e1fde1,stroke:#333,stroke-width:2px
    classDef identity fill:#fef3e1,stroke:#333,stroke-width:2px

    %% Subgraph Styling
    style REG fill:#f5f5f5,stroke:#333,stroke-width:2px
    style AKS fill:#f5f5f5,stroke:#333,stroke-width:2px
    style NET fill:#f5f5f5,stroke:#333,stroke-width:2px
    style ID fill:#f5f5f5,stroke:#333,stroke-width:2px
```

### AKS Networking Flow
```mermaid
graph LR
    %% External Access Layer
    subgraph EXT[External Access]
        direction TB
        ING(Ingress Controller)
        AGW(Application Gateway)
        WAF(WAF Policy)
        style ING fill:#e1f3fe
        style AGW fill:#e1f3fe
        style WAF fill:#e1f3fe
    end

    %% AKS Network Layer
    subgraph NET[AKS Networking]
        direction TB
        CNI(Azure CNI)
        POD(Pod Network)
        SVC(Service Network)
        style CNI fill:#fde1e1
        style POD fill:#fde1e1
        style SVC fill:#fde1e1
    end

    %% Security Layer
    subgraph SEC[Security]
        direction TB
        NSP(Network Policy)
        PVT(Private Link)
        FW(Azure Firewall)
        style NSP fill:#e1fde1
        style PVT fill:#e1fde1
        style FW fill:#e1fde1
    end

    %% Traffic Flow
    ING -- "1. Request" --> AGW
    AGW -- "2. Inspect" --> WAF
    WAF -- "3. Route" --> CNI
    CNI -- "4. Direct" --> POD
    CNI -- "5. Connect" --> SVC
    POD -- "6. Enforce" --> NSP
    SVC -- "7. Access" --> PVT
    PVT -- "8. Filter" --> FW

    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px
    classDef external fill:#e1f3fe,stroke:#333,stroke-width:2px
    classDef network fill:#fde1e1,stroke:#333,stroke-width:2px
    classDef security fill:#e1fde1,stroke:#333,stroke-width:2px

    %% Subgraph Styling
    style EXT fill:#f5f5f5,stroke:#333,stroke-width:2px
    style NET fill:#f5f5f5,stroke:#333,stroke-width:2px
    style SEC fill:#f5f5f5,stroke:#333,stroke-width:2px

    %% Link Styling
    linkStyle default stroke-width:2px,fill:none,stroke:gray
```

### Container Deployment Flow
```mermaid
sequenceDiagram
    autonumber
    participant Dev as Developer
    participant ACR as Container Registry
    participant AKS as Kubernetes Cluster
    participant APP as Application

    rect rgb(240, 240, 240)
        Note over Dev,ACR: Image Build & Push Phase
        Dev->>+ACR: Build Container Image
        Dev->>ACR: Push Image to Registry
        ACR-->>ACR: Vulnerability Scan
    end

    rect rgb(230, 245, 255)
        Note over ACR,AKS: Deployment Phase
        AKS->>+ACR: Pull Container Image
        ACR-->>-AKS: Image Retrieved
        AKS->>AKS: Create Pod
        AKS->>+APP: Initialize Container
    end

    rect rgb(240, 255, 240)
        Note over APP,AKS: Validation Phase
        APP->>APP: Run Health Checks
        APP-->>-AKS: Health Status
        AKS->>AKS: Update Pod Status
    end

    rect rgb(255, 240, 240)
        Note over AKS,Dev: Notification Phase
        AKS-->>Dev: Deployment Complete
    end

    Note over Dev,APP: End-to-End Deployment Pipeline
```

### Security and Access Flow
```mermaid
flowchart TB
    subgraph "Authentication"
        AAD["Azure AD"]
        SP["Service Principal"]
        MI["Managed Identity"]
    end

    subgraph "Authorization"
        ROLE["Azure RBAC"]
        POL["Azure Policy"]
        NSP["Network Policy"]
    end

    subgraph "Container Security"
        SCAN["Image Scanning"]
        PRIV["Privileged Access"]
        NET["Network Isolation"]
    end

    AAD --> SP
    AAD --> MI
    SP --> ROLE
    MI --> ROLE
    ROLE --> POL
    POL --> NSP
    NSP --> NET
    NET --> PRIV
    PRIV --> SCAN
```

### Monitoring and Scaling Flow
```mermaid
flowchart LR
    subgraph "Metrics"
        CPU["CPU Usage"]
        MEM["Memory Usage"]
        NET["Network I/O"]
    end

    subgraph "Auto-scaling"
        HPA["Horizontal Pod Autoscaler"]
        CA["Cluster Autoscaler"]
        KEDA["KEDA"]
    end

    subgraph "Monitoring"
        AZM["Azure Monitor"]
        LOG["Log Analytics"]
        ALT["Alerts"]
    end

    CPU --> HPA
    MEM --> HPA
    NET --> KEDA
    HPA --> CA
    KEDA --> CA
    CA --> AZM
    AZM --> LOG
    LOG --> ALT
```
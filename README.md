# Azure Infrastructure as Code with Terraform

This repository contains a production-ready Terraform configuration for deploying a comprehensive Azure infrastructure. The infrastructure is designed to be modular, secure, and scalable, suitable for various enterprise applications.

## Architecture Overview

The infrastructure is organized into specialized modules, each handling specific aspects of the Azure environment:

### Modules Structure
```
├── modules/
│   ├── networking/     # Network infrastructure
│   ├── compute/        # Compute resources
│   ├── storage/        # Storage and databases
│   ├── security/       # Security and identity
│   └── monitoring/     # Monitoring and logging
```

## Features

### Networking
- Virtual Network with segregated subnets
- Network Security Groups with predefined security rules
- Load Balancer for traffic distribution
- Subnet service endpoints for secure service access

### Compute
- Virtual Machine Scale Set with auto-scaling capabilities
- Azure Kubernetes Service (AKS) cluster
- SSH key management through Key Vault
- Load-balanced compute resources

### Storage
- Azure Storage Account with secure configuration
- Azure SQL Database with backup policies
- Private endpoints for secure access
- Data encryption at rest and in transit

### Security
- Azure Key Vault for secrets management
- Managed Identities for secure service authentication
- Custom RBAC roles for least-privilege access
- Network security rules and policies

### Monitoring
- Log Analytics Workspace for centralized logging
- Application Insights for application monitoring
- Metric alerts for resource utilization
- Diagnostic settings for audit and compliance

## Prerequisites

- Azure subscription
- Azure CLI installed and configured
- Terraform >= 1.0
- Sufficient permissions to create resources in Azure

## Quick Start

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **Configure variables**
   Create a `terraform.tfvars` file:
   ```hcl
   project_name        = "your-project"
   environment         = "dev"
   location           = "eastus"
   address_space      = ["10.0.0.0/16"]
   admin_username     = "adminuser"
   sql_admin_login    = "sqladmin"
   sql_admin_password = "your-secure-password"
   alert_email        = "your-email@domain.com"
   ```

3. **Initialize Terraform**
   ```bash
   terraform init
   ```

4. **Review the plan**
   ```bash
   terraform plan
   ```

5. **Apply the configuration**
   ```bash
   terraform apply
   ```

## Module Configuration

### Networking Module
- **Purpose**: Establishes the network foundation
- **Key Components**: VNet, Subnets, NSGs, Load Balancer
- **Usage**: Configure CIDR ranges and security rules

### Compute Module
- **Purpose**: Manages compute resources
- **Key Components**: VMSS, AKS, Auto-scaling
- **Usage**: Define VM sizes and scaling parameters

### Storage Module
- **Purpose**: Handles data storage and databases
- **Key Components**: Storage Account, SQL Database
- **Usage**: Configure storage tiers and backup policies

### Security Module
- **Purpose**: Manages security and access control
- **Key Components**: Key Vault, Managed Identities, RBAC
- **Usage**: Define access policies and security rules

### Monitoring Module
- **Purpose**: Provides monitoring and logging
- **Key Components**: Log Analytics, App Insights, Alerts
- **Usage**: Configure monitoring thresholds and alert rules

## Best Practices

1. **State Management**
   - Use remote state storage
   - Enable state locking
   - Implement state backup

2. **Security**
   - Follow least-privilege principle
   - Enable encryption for all resources
   - Use service endpoints where applicable

3. **Monitoring**
   - Configure appropriate alert thresholds
   - Set up proper log retention
   - Enable diagnostic settings

## Maintenance

### Updates
- Regularly update provider versions
- Review and update security rules
- Check for deprecated resources

### Backup
- Enable backup for critical resources
- Configure appropriate retention policies
- Test recovery procedures

## Troubleshooting

Common issues and solutions:

1. **Authentication Issues**
   - Verify Azure CLI authentication
   - Check service principal permissions
   - Validate Key Vault access policies

2. **Network Issues**
   - Verify NSG rules
   - Check subnet configurations
   - Validate service endpoints

3. **Resource Provisioning**
   - Check quota limits
   - Verify resource naming
   - Review dependency chain

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
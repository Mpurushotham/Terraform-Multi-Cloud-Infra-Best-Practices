project_name = "multicloud-project"
environment  = "prod"

# AWS Configuration
aws_region  = "us-west-2"
aws_profile = "prod"

# Azure Configuration
azure_subscription_id = "your-subscription-id"
azure_tenant_id      = "your-tenant-id"
azure_location       = "eastus2"

# GCP Configuration
gcp_project_id = "your-project-id"
gcp_region     = "us-central1"

# Network Configuration
vpc_cidr = "10.2.0.0/16"
subnet_cidrs = {
  aws_public    = "10.2.1.0/24"
  aws_private   = "10.2.2.0/24"
  azure_public  = "10.2.3.0/24"
  azure_private = "10.2.4.0/24"
  gcp_public    = "10.2.5.0/24"
  gcp_private   = "10.2.6.0/24"
}

# Compute Configuration
instance_types = {
  aws   = "t3.medium"
  azure = "Standard_D2s_v3"
  gcp   = "e2-medium"
}

# Storage Configuration
storage_config = {
  aws_bucket_name    = "prod-multicloud-bucket"
  azure_account_name = "prodmulticloudstore"
  gcp_bucket_name    = "prod-multicloud-bucket"
}
project_name = "multicloud-project"
environment  = "dev"

# AWS Configuration
aws_region  = "us-west-2"
aws_profile = "dev"

# Azure Configuration
azure_subscription_id = "your-subscription-id"
azure_tenant_id      = "your-tenant-id"
azure_location       = "eastus2"

# GCP Configuration
gcp_project_id = "your-project-id"
gcp_region     = "us-central1"

# Network Configuration
vpc_cidr = "10.0.0.0/16"
subnet_cidrs = {
  aws_public    = "10.0.1.0/24"
  aws_private   = "10.0.2.0/24"
  azure_public  = "10.0.3.0/24"
  azure_private = "10.0.4.0/24"
  gcp_public    = "10.0.5.0/24"
  gcp_private   = "10.0.6.0/24"
}

# Compute Configuration
instance_types = {
  aws   = "t3.micro"
  azure = "Standard_B1s"
  gcp   = "e2-micro"
}

# Storage Configuration
storage_config = {
  aws_bucket_name    = "dev-multicloud-bucket"
  azure_account_name = "devmulticloudstore"
  gcp_bucket_name    = "dev-multicloud-bucket"
}
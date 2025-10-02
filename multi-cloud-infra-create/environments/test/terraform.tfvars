project_name = "multicloud-project"
environment  = "test"

# AWS Configuration
aws_region  = "us-west-2"
aws_profile = "test"

# Azure Configuration
azure_subscription_id = "your-subscription-id"
azure_tenant_id      = "your-tenant-id"
azure_location       = "eastus2"

# GCP Configuration
gcp_project_id = "your-project-id"
gcp_region     = "us-central1"

# Network Configuration
vpc_cidr = "10.1.0.0/16"
subnet_cidrs = {
  aws_public    = "10.1.1.0/24"
  aws_private   = "10.1.2.0/24"
  azure_public  = "10.1.3.0/24"
  azure_private = "10.1.4.0/24"
  gcp_public    = "10.1.5.0/24"
  gcp_private   = "10.1.6.0/24"
}

# Compute Configuration
instance_types = {
  aws   = "t3.small"
  azure = "Standard_B2s"
  gcp   = "e2-small"
}

# Storage Configuration
storage_config = {
  aws_bucket_name    = "test-multicloud-bucket"
  azure_account_name = "testmulticloudstore"
  gcp_bucket_name    = "test-multicloud-bucket"
}
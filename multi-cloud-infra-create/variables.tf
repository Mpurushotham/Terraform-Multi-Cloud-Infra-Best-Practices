# Global Variables
variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment (dev, test, prod)"
  type        = string
}

# AWS Variables
variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "aws_profile" {
  description = "AWS profile to use"
  type        = string
  default     = "default"
}

# Azure Variables
variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
}

variable "azure_location" {
  description = "Azure region"
  type        = string
}

# GCP Variables
variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

# Network Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC/VNet"
  type        = string
}

variable "subnet_cidrs" {
  description = "CIDR blocks for subnets"
  type        = map(string)
}

# Compute Variables
variable "instance_types" {
  description = "Instance types for each cloud provider"
  type = object({
    aws   = string
    azure = string
    gcp   = string
  })
}

# Storage Variables
variable "storage_config" {
  description = "Storage configuration for each cloud provider"
  type = object({
    aws_bucket_name   = string
    azure_account_name = string
    gcp_bucket_name   = string
  })
}
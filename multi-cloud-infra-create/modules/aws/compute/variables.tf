variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the instances"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the instances"
  type        = string
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
}

variable "min_size" {
  description = "Minimum size of the auto scaling group"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum size of the auto scaling group"
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Desired capacity of the auto scaling group"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "enable_ecs" {
  description = "Whether to enable ECS cluster"
  type        = bool
  default     = false
}
# Provider configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "tfstate-951013217919-eu-central-1"
    key    = "ecs-demo/terraform.tfstate"
    region = "eu-central-1"
  }
}

provider "aws" {
  region = var.aws_region
}

# Variables
variable "aws_region" {
  description = "AWS region, ve kterem se vytvari vsechny zdroje"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Prefix pro jmena vsech zdroju"
  type        = string
  default     = "ecs-nginx-demo"
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

# pro účely úkolu použijeme existujici default VPC. V reálné aplikaci použijeme VPC vlastní.
data "aws_vpc" "myvpc" {
  default = true
}

data "aws_subnets" "albsubnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.myvpc.id]
  }
}

# pro účely úkolu použijeme stejné subnets. V praxi použijeme různé subnets pro ALB a ECS tasks.
data "aws_subnets" "ecssubnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.myvpc.id]
  }
}
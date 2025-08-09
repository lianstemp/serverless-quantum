variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Name of the S3 bucket for TSP results"
  type        = string
  default     = "quantum-serverless-demo-results"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "demo"
}

variable "dataset_file_path" {
  description = "Path to the TSP dataset file"
  type        = string
  default     = "../dataset/tsp_10000_dataset.npz"
}

variable "heatmap_file_path" {
  description = "Path to the TSP heatmap file"
  type        = string
  default     = "../dataset/tsp_10000_heatmap.png"
}

variable "assume_role_service" {
  description = "AWS service that can assume the IAM role"
  type        = string
  default     = "lambda.amazonaws.com"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Project     = "Serverless Quantum Demo"
    Demo        = "Serverless Meets Quantum"
    Technology  = "Amazon Braket + Lambda"
    UseCase     = "TSP Optimization"
    ManagedBy   = "Terraform"
  }
} 
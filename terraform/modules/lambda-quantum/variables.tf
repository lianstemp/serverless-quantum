variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "quantum-tsp-solver"
}

variable "lambda_role_arn" {
  description = "ARN of the IAM role for Lambda function"
  type        = string
}

variable "lambda_role_name" {
  description = "Name of the IAM role for Lambda function"
  type        = string
}

variable "bucket_name" {
  description = "Name of the S3 bucket for TSP data"
  type        = string
}

variable "aws_region" {
  description = "AWS region where resources are deployed"
  type        = string
  default     = "us-east-1"
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}

variable "api_gateway_execution_arn" {
  description = "Execution ARN of the API Gateway"
  type        = string
}

variable "numpy_layer_arn" {
  description = "ARN of the NumPy Lambda layer"
  type        = string
}

variable "braket_sdk_layer_arn" {
  description = "ARN of the Amazon Braket SDK Lambda layer"
  type        = string
}

variable "braket_schemas_layer_arn" {
  description = "ARN of the Amazon Braket Schemas Lambda layer"
  type        = string
} 
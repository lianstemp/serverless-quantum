variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
  default     = "tsp-optimization-api"
}

variable "stage_name" {
  description = "Name of the API Gateway stage"
  type        = string
  default     = "prod"
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}

variable "quantum_lambda_invoke_arn" {
  description = "Invoke ARN of the quantum Lambda function"
  type        = string
}

variable "classical_lambda_invoke_arn" {
  description = "Invoke ARN of the classical Lambda function"
  type        = string
} 
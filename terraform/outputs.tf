output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.s3.bucket_name
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.s3.bucket_arn
}

output "bucket_domain_name" {
  description = "Domain name of the S3 bucket"
  value       = module.s3.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket"
  value       = module.s3.bucket_regional_domain_name
}

output "dataset_object_key" {
  description = "S3 object key for the TSP dataset"
  value       = module.s3.dataset_object_key
}

output "heatmap_object_key" {
  description = "S3 object key for the TSP heatmap"
  value       = module.s3.heatmap_object_key
}

output "dataset_s3_uri" {
  description = "Complete S3 URI for the dataset file"
  value       = module.s3.dataset_s3_uri
}

output "heatmap_s3_uri" {
  description = "Complete S3 URI for the heatmap file"
  value       = module.s3.heatmap_s3_uri
}

output "s3_access_role_arn" {
  description = "ARN of the IAM role for S3 access"
  value       = module.iam.role_arn
}

output "s3_access_policy_arn" {
  description = "ARN of the IAM policy for S3 access"
  value       = module.iam.policy_arn
}

output "instance_profile_arn" {
  description = "ARN of the instance profile"
  value       = module.iam.instance_profile_arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = module.iam.instance_profile_name
}

# Lambda Functions Outputs
output "quantum_lambda_function_name" {
  description = "Name of the quantum Lambda function"
  value       = module.lambda_quantum.function_name
}

output "quantum_lambda_function_arn" {
  description = "ARN of the quantum Lambda function"
  value       = module.lambda_quantum.function_arn
}

output "classical_lambda_function_name" {
  description = "Name of the classical Lambda function"
  value       = module.lambda_classical.function_name
}

output "classical_lambda_function_arn" {
  description = "ARN of the classical Lambda function"
  value       = module.lambda_classical.function_arn
}

# API Gateway Outputs
output "api_gateway_id" {
  description = "ID of the API Gateway"
  value       = module.api_gateway.api_id
}

output "api_gateway_invoke_url" {
  description = "Invoke URL of the API Gateway"
  value       = module.api_gateway.api_invoke_url
}

output "quantum_endpoint_url" {
  description = "Full URL for the quantum TSP solver endpoint"
  value       = module.api_gateway.quantum_endpoint_url
}

output "classical_endpoint_url" {
  description = "Full URL for the classical TSP solver endpoint"
  value       = module.api_gateway.classical_endpoint_url
}

output "api_key_id" {
  description = "ID of the API key"
  value       = module.api_gateway.api_key_id
}

output "api_key_value" {
  description = "Value of the API key"
  value       = module.api_gateway.api_key_value
  sensitive   = true
}

# Braket Policy Outputs
output "braket_policy_arn" {
  description = "ARN of the Braket IAM policy"
  value       = module.iam.braket_policy_arn
}

output "braket_policy_name" {
  description = "Name of the Braket IAM policy"
  value       = module.iam.braket_policy_name
}

# Lambda Layers Outputs
output "numpy_layer_arn" {
  description = "ARN of the NumPy Lambda layer"
  value       = module.lambda_layers.numpy_layer_arn
}

output "braket_sdk_layer_arn" {
  description = "ARN of the Amazon Braket SDK Lambda layer"
  value       = module.lambda_layers.braket_sdk_layer_arn
}

output "braket_schemas_layer_arn" {
  description = "ARN of the Amazon Braket Schemas Lambda layer"
  value       = module.lambda_layers.braket_schemas_layer_arn
} 
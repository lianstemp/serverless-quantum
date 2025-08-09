output "numpy_layer_arn" {
  description = "ARN of the NumPy Lambda layer"
  value       = aws_lambda_layer_version.numpy_layer.arn
}

output "numpy_layer_version" {
  description = "Version of the NumPy Lambda layer"
  value       = aws_lambda_layer_version.numpy_layer.version
}

output "braket_sdk_layer_arn" {
  description = "ARN of the Amazon Braket SDK Lambda layer"
  value       = aws_lambda_layer_version.braket_sdk_layer.arn
}

output "braket_sdk_layer_version" {
  description = "Version of the Amazon Braket SDK Lambda layer"
  value       = aws_lambda_layer_version.braket_sdk_layer.version
}

output "braket_schemas_layer_arn" {
  description = "ARN of the Amazon Braket Schemas Lambda layer"
  value       = aws_lambda_layer_version.braket_schemas_layer.arn
}

output "braket_schemas_layer_version" {
  description = "Version of the Amazon Braket Schemas Lambda layer"
  value       = aws_lambda_layer_version.braket_schemas_layer.version
} 
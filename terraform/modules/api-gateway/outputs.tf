output "api_id" {
  description = "ID of the API Gateway"
  value       = aws_api_gateway_rest_api.tsp_api.id
}

output "api_execution_arn" {
  description = "Execution ARN of the API Gateway"
  value       = aws_api_gateway_rest_api.tsp_api.execution_arn
}

output "api_invoke_url" {
  description = "Invoke URL of the API Gateway"
  value       = aws_api_gateway_stage.tsp_api_stage.invoke_url
}

output "quantum_endpoint_url" {
  description = "Full URL for the quantum endpoint"
  value       = "${aws_api_gateway_stage.tsp_api_stage.invoke_url}/quantum"
}

output "classical_endpoint_url" {
  description = "Full URL for the classical endpoint"
  value       = "${aws_api_gateway_stage.tsp_api_stage.invoke_url}/classical"
}

output "api_key_id" {
  description = "ID of the API key"
  value       = aws_api_gateway_api_key.tsp_api_key.id
}

output "api_key_value" {
  description = "Value of the API key"
  value       = aws_api_gateway_api_key.tsp_api_key.value
  sensitive   = true
}

output "usage_plan_id" {
  description = "ID of the usage plan"
  value       = aws_api_gateway_usage_plan.tsp_usage_plan.id
}

output "stage_name" {
  description = "Name of the API Gateway stage"
  value       = aws_api_gateway_stage.tsp_api_stage.stage_name
} 
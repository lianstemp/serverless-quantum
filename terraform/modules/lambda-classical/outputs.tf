output "function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.classical_tsp_solver.function_name
}

output "function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.classical_tsp_solver.arn
}

output "function_invoke_arn" {
  description = "Invoke ARN of the Lambda function"
  value       = aws_lambda_function.classical_tsp_solver.invoke_arn
}

output "function_alias_arn" {
  description = "ARN of the Lambda function alias"
  value       = aws_lambda_alias.classical_tsp_solver_alias.arn
}

output "log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.lambda_logs.name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.lambda_logs.arn
} 
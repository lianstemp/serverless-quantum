# Archive source code only (no dependencies - using layers)
data "archive_file" "quantum_lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/src"
  output_path = "${path.module}/quantum_tsp_solver.zip"
}

# Lambda function for quantum TSP solver using AWS Braket
resource "aws_lambda_function" "quantum_tsp_solver" {
  filename         = data.archive_file.quantum_lambda_zip.output_path
  function_name    = var.function_name
  role            = var.lambda_role_arn
  handler         = "lambda_function.lambda_handler"
  source_code_hash = data.archive_file.quantum_lambda_zip.output_base64sha256
  runtime         = "python3.13"
  timeout         = 300  # 5 minutes for quantum processing
  memory_size     = 1024

  # Use Lambda layers for dependencies
  layers = [
    var.numpy_layer_arn,
    var.braket_sdk_layer_arn,
    var.braket_schemas_layer_arn
  ]

  environment {
    variables = {
      BUCKET_NAME = var.bucket_name
      BRAKET_REGION = var.aws_region
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_cloudwatch_log_group.lambda_logs,
  ]

  tags = merge(var.common_tags, {
    Name = "Quantum TSP Solver"
    Type = "Quantum Computing"
    Service = "AWS Braket"
  })
}

# CloudWatch log group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = 7
  
  lifecycle {
    ignore_changes = [name]
  }
  
  tags = merge(var.common_tags, {
    Name = "Quantum TSP Solver Logs"
  })
}

# IAM policy attachment for CloudWatch logs
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = var.lambda_role_name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda permission for API Gateway
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.quantum_tsp_solver.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${var.api_gateway_execution_arn}/*/*"
}

# Lambda alias for production
resource "aws_lambda_alias" "quantum_tsp_solver_alias" {
  name             = "production"
  description      = "Production alias for quantum TSP solver"
  function_name    = aws_lambda_function.quantum_tsp_solver.function_name
  function_version = "$LATEST"

  depends_on = [aws_lambda_function.quantum_tsp_solver]
}
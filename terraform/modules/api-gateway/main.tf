# REST API Gateway
resource "aws_api_gateway_rest_api" "tsp_api" {
  name        = var.api_name
  description = "TSP Optimization API - Quantum vs Classical Comparison"
  
  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = merge(var.common_tags, {
    Name = "TSP Optimization API"
    Purpose = "Quantum vs Classical Comparison"
  })
}

# API Gateway Deployment
resource "aws_api_gateway_deployment" "tsp_api_deployment" {
  depends_on = [
    aws_api_gateway_method.quantum_post,
    aws_api_gateway_method.classical_post,
    aws_api_gateway_method.quantum_options,
    aws_api_gateway_method.classical_options,
    aws_api_gateway_integration.quantum_integration,
    aws_api_gateway_integration.classical_integration,
    aws_api_gateway_integration.quantum_options_integration,
    aws_api_gateway_integration.classical_options_integration,
  ]

  rest_api_id = aws_api_gateway_rest_api.tsp_api.id

  lifecycle {
    create_before_destroy = true
  }
  
  # Force new deployment when configuration changes
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.quantum_resource.id,
      aws_api_gateway_resource.classical_resource.id,
      aws_api_gateway_method.quantum_post.id,
      aws_api_gateway_method.classical_post.id,
      aws_api_gateway_integration.quantum_integration.id,
      aws_api_gateway_integration.classical_integration.id,
    ]))
  }
}

# API Gateway Stage
resource "aws_api_gateway_stage" "tsp_api_stage" {
  deployment_id = aws_api_gateway_deployment.tsp_api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  stage_name    = var.stage_name

  tags = merge(var.common_tags, {
    Name = "TSP API ${var.stage_name} Stage"
  })
}

# CloudWatch Log Group for API Gateway
resource "aws_cloudwatch_log_group" "api_gateway_logs" {
  name              = "/aws/apigateway/${var.api_name}"
  retention_in_days = 7
  
  lifecycle {
    ignore_changes = [name]
  }
  
  tags = merge(var.common_tags, {
    Name = "TSP API Gateway Logs"
  })
}

# API Gateway Method Settings (simplified - no logging to avoid CloudWatch role requirement)
resource "aws_api_gateway_method_settings" "tsp_api_settings" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  stage_name  = aws_api_gateway_stage.tsp_api_stage.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled    = true
    
    throttling_rate_limit  = 100
    throttling_burst_limit = 200
  }
}

# CORS Configuration
resource "aws_api_gateway_gateway_response" "cors" {
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  response_type = "DEFAULT_4XX"

  response_templates = {
    "application/json" = jsonencode({
      message = "$context.error.messageString"
    })
  }

  response_parameters = {
    "gatewayresponse.header.Access-Control-Allow-Origin"  = "'*'"
    "gatewayresponse.header.Access-Control-Allow-Methods" = "'GET,POST,OPTIONS'"
    "gatewayresponse.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
  }
}

# === QUANTUM ENDPOINT ===

# Quantum resource
resource "aws_api_gateway_resource" "quantum_resource" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  parent_id   = aws_api_gateway_rest_api.tsp_api.root_resource_id
  path_part   = "quantum"
}

# Quantum POST method
resource "aws_api_gateway_method" "quantum_post" {
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  resource_id   = aws_api_gateway_resource.quantum_resource.id
  http_method   = "POST"
  authorization = "NONE"
  
  request_models = {
    "application/json" = aws_api_gateway_model.tsp_request_model.name
  }
}

# Quantum OPTIONS method for CORS
resource "aws_api_gateway_method" "quantum_options" {
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  resource_id   = aws_api_gateway_resource.quantum_resource.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

# Quantum Lambda integration
resource "aws_api_gateway_integration" "quantum_integration" {
  rest_api_id             = aws_api_gateway_rest_api.tsp_api.id
  resource_id             = aws_api_gateway_resource.quantum_resource.id
  http_method             = aws_api_gateway_method.quantum_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.quantum_lambda_invoke_arn
}

# Quantum OPTIONS integration for CORS
resource "aws_api_gateway_integration" "quantum_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.quantum_resource.id
  http_method = aws_api_gateway_method.quantum_options.http_method
  type        = "MOCK"
  
  request_templates = {
    "application/json" = jsonencode({
      statusCode = 200
    })
  }
}

# Quantum OPTIONS method response
resource "aws_api_gateway_method_response" "quantum_options_response" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.quantum_resource.id
  http_method = aws_api_gateway_method.quantum_options.http_method
  status_code = "200"
  
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

# Quantum OPTIONS integration response
resource "aws_api_gateway_integration_response" "quantum_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.quantum_resource.id
  http_method = aws_api_gateway_method.quantum_options.http_method
  status_code = aws_api_gateway_method_response.quantum_options_response.status_code
  
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }
}

# === CLASSICAL ENDPOINT ===

# Classical resource
resource "aws_api_gateway_resource" "classical_resource" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  parent_id   = aws_api_gateway_rest_api.tsp_api.root_resource_id
  path_part   = "classical"
}

# Classical POST method
resource "aws_api_gateway_method" "classical_post" {
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  resource_id   = aws_api_gateway_resource.classical_resource.id
  http_method   = "POST"
  authorization = "NONE"
  
  request_models = {
    "application/json" = aws_api_gateway_model.tsp_request_model.name
  }
}

# Classical OPTIONS method for CORS
resource "aws_api_gateway_method" "classical_options" {
  rest_api_id   = aws_api_gateway_rest_api.tsp_api.id
  resource_id   = aws_api_gateway_resource.classical_resource.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

# Classical Lambda integration
resource "aws_api_gateway_integration" "classical_integration" {
  rest_api_id             = aws_api_gateway_rest_api.tsp_api.id
  resource_id             = aws_api_gateway_resource.classical_resource.id
  http_method             = aws_api_gateway_method.classical_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.classical_lambda_invoke_arn
}

# Classical OPTIONS integration for CORS
resource "aws_api_gateway_integration" "classical_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.classical_resource.id
  http_method = aws_api_gateway_method.classical_options.http_method
  type        = "MOCK"
  
  request_templates = {
    "application/json" = jsonencode({
      statusCode = 200
    })
  }
}

# Classical OPTIONS method response
resource "aws_api_gateway_method_response" "classical_options_response" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.classical_resource.id
  http_method = aws_api_gateway_method.classical_options.http_method
  status_code = "200"
  
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

# Classical OPTIONS integration response
resource "aws_api_gateway_integration_response" "classical_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.tsp_api.id
  resource_id = aws_api_gateway_resource.classical_resource.id
  http_method = aws_api_gateway_method.classical_options.http_method
  status_code = aws_api_gateway_method_response.classical_options_response.status_code
  
  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }
}

# === REQUEST/RESPONSE MODELS ===

# Request model for TSP solve request
resource "aws_api_gateway_model" "tsp_request_model" {
  rest_api_id  = aws_api_gateway_rest_api.tsp_api.id
  name         = "TSPRequest"
  content_type = "application/json"
  
  schema = jsonencode({
    "$schema" = "http://json-schema.org/draft-04/schema#"
    title     = "TSP Request Model"
    type      = "object"
    properties = {
      cities = {
        type = "array"
        items = {
          type = "integer"
        }
        description = "List of city indices to solve TSP for"
      }
    }
    required = ["cities"]
  })
}

# API Key for rate limiting (optional)
resource "aws_api_gateway_api_key" "tsp_api_key" {
  name = "${var.api_name}-key"
  
  tags = merge(var.common_tags, {
    Name = "TSP API Key"
  })
}

# Usage plan
resource "aws_api_gateway_usage_plan" "tsp_usage_plan" {
  name         = "${var.api_name}-usage-plan"
  description  = "Usage plan for TSP API"

  api_stages {
    api_id = aws_api_gateway_rest_api.tsp_api.id
    stage  = aws_api_gateway_stage.tsp_api_stage.stage_name
  }

  quota_settings {
    limit  = 1000
    period = "DAY"
  }

  throttle_settings {
    rate_limit  = 100
    burst_limit = 200
  }
  
  tags = merge(var.common_tags, {
    Name = "TSP API Usage Plan"
  })
}

# Usage plan key
resource "aws_api_gateway_usage_plan_key" "tsp_usage_plan_key" {
  key_id        = aws_api_gateway_api_key.tsp_api_key.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.tsp_usage_plan.id
} 
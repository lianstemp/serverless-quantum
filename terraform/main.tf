terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0"
}

provider "aws" {
  region = var.aws_region
}

# Common tags for all resources
locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = "Serverless Quantum Demo"
      ManagedBy   = "Terraform"
    }
  )
}

# S3 module for TSP results storage
module "s3" {
  source = "./modules/s3"

  bucket_name        = var.bucket_name
  dataset_file_path  = var.dataset_file_path
  heatmap_file_path  = var.heatmap_file_path
  common_tags        = local.common_tags
}

# IAM module for Lambda and Braket access
module "iam" {
  source = "./modules/iam"

  role_name            = "quantum-serverless-demo-role"
  policy_name          = "quantum-serverless-demo-policy"
  bucket_arn           = module.s3.bucket_arn
  assume_role_service  = var.assume_role_service
  common_tags          = local.common_tags
}

# Lambda layers module for dependencies
module "lambda_layers" {
  source = "./modules/lambda-layers"

  common_tags = local.common_tags
}

# Lambda module for quantum TSP solver
module "lambda_quantum" {
  source = "./modules/lambda-quantum"

  function_name             = "quantum-tsp-solver"
  lambda_role_arn           = module.iam.role_arn
  lambda_role_name          = module.iam.role_name
  bucket_name               = module.s3.bucket_name
  aws_region                = var.aws_region
  api_gateway_execution_arn = module.api_gateway.api_execution_arn
  numpy_layer_arn           = module.lambda_layers.numpy_layer_arn
  braket_sdk_layer_arn      = module.lambda_layers.braket_sdk_layer_arn
  braket_schemas_layer_arn  = module.lambda_layers.braket_schemas_layer_arn
  common_tags               = local.common_tags
}

# Lambda module for classical TSP solver
module "lambda_classical" {
  source = "./modules/lambda-classical"

  function_name             = "classical-tsp-solver"
  lambda_role_arn           = module.iam.role_arn
  lambda_role_name          = module.iam.role_name
  bucket_name               = module.s3.bucket_name
  api_gateway_execution_arn = module.api_gateway.api_execution_arn
  numpy_layer_arn           = module.lambda_layers.numpy_layer_arn
  common_tags               = local.common_tags
}

# API Gateway module for TSP endpoints
module "api_gateway" {
  source = "./modules/api-gateway"

  api_name                     = "tsp-optimization-api"
  stage_name                   = "prod"
  quantum_lambda_invoke_arn    = module.lambda_quantum.function_invoke_arn
  classical_lambda_invoke_arn  = module.lambda_classical.function_invoke_arn
  common_tags                  = local.common_tags
} 
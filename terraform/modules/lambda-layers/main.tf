# Build all layers using single script first
resource "null_resource" "layers_build" {
  triggers = {
    build_script = filebase64sha256("${path.module}/build_layers.sh")
    timestamp = timestamp()
  }

  provisioner "local-exec" {
    command = "cd ${path.module} && chmod +x build_layers.sh && ./build_layers.sh"
  }
}

# Lambda layer for numpy (shared by both quantum and classical functions)
resource "aws_lambda_layer_version" "numpy_layer" {
  layer_name = "numpy"
  filename   = "${path.module}/numpy.zip"
  
  compatible_runtimes = ["python3.11", "python3.12", "python3.13"]
  description         = "NumPy library for scientific computing"
  
  source_code_hash = null_resource.layers_build.id

  depends_on = [null_resource.layers_build]

  lifecycle {
    replace_triggered_by = [null_resource.layers_build]
  }
}

# Lambda layer for Amazon Braket SDK (for quantum functions)
resource "aws_lambda_layer_version" "braket_sdk_layer" {
  layer_name = "amazon-braket-sdk"
  filename   = "${path.module}/amazon-braket-sdk.zip"
  
  compatible_runtimes = ["python3.11", "python3.12", "python3.13"]
  description         = "Amazon Braket SDK for quantum computing"
  
  source_code_hash = null_resource.layers_build.id

  depends_on = [null_resource.layers_build]

  lifecycle {
    replace_triggered_by = [null_resource.layers_build]
  }
}

# Lambda layer for Amazon Braket Schemas
resource "aws_lambda_layer_version" "braket_schemas_layer" {
  layer_name = "amazon-braket-schemas"
  filename   = "${path.module}/amazon-braket-schemas.zip"
  
  compatible_runtimes = ["python3.11", "python3.12", "python3.13"]
  description         = "Amazon Braket Schemas for quantum computing"
  
  source_code_hash = null_resource.layers_build.id

  depends_on = [null_resource.layers_build]

  lifecycle {
    replace_triggered_by = [null_resource.layers_build]
  }
} 
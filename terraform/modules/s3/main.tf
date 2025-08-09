# S3 bucket for storing TSP results
resource "aws_s3_bucket" "tsp_results" {
  bucket        = var.bucket_name
  force_destroy = true
  
  tags = merge(var.common_tags, {
    Name = "TSP Results Bucket"
  })
}

# S3 bucket versioning
resource "aws_s3_bucket_versioning" "tsp_results_versioning" {
  bucket = aws_s3_bucket.tsp_results.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "tsp_results_encryption" {
  bucket = aws_s3_bucket.tsp_results.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block
resource "aws_s3_bucket_public_access_block" "tsp_results_pab" {
  bucket = aws_s3_bucket.tsp_results.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 bucket lifecycle configuration
resource "aws_s3_bucket_lifecycle_configuration" "tsp_results_lifecycle" {
  bucket = aws_s3_bucket.tsp_results.id

  rule {
    id     = "transition_to_ia"
    status = "Enabled"
    
    filter {}  # Apply to all objects in bucket

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER"
    }
  }
}

# Upload TSP dataset file
resource "aws_s3_object" "tsp_dataset" {
  bucket = aws_s3_bucket.tsp_results.id
  key    = "datasets/tsp_10000_dataset.npz"
  source = var.dataset_file_path
  etag   = filemd5(var.dataset_file_path)
  
  tags = merge(var.common_tags, {
    Name = "TSP 10000 Dataset"
    Type = "Dataset"
  })
}

# Upload TSP heatmap file
resource "aws_s3_object" "tsp_heatmap" {
  bucket = aws_s3_bucket.tsp_results.id
  key    = "visualizations/tsp_10000_heatmap.png"
  source = var.heatmap_file_path
  etag   = filemd5(var.heatmap_file_path)
  
  tags = merge(var.common_tags, {
    Name = "TSP 10000 Heatmap"
    Type = "Visualization"
  })
} 
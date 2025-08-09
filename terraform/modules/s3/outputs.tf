output "bucket_id" {
  description = "ID of the S3 bucket"
  value       = aws_s3_bucket.tsp_results.id
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.tsp_results.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.tsp_results.arn
}

output "bucket_domain_name" {
  description = "Domain name of the S3 bucket"
  value       = aws_s3_bucket.tsp_results.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket"
  value       = aws_s3_bucket.tsp_results.bucket_regional_domain_name
}

output "dataset_object_key" {
  description = "S3 object key for the TSP dataset"
  value       = aws_s3_object.tsp_dataset.key
}

output "heatmap_object_key" {
  description = "S3 object key for the TSP heatmap"
  value       = aws_s3_object.tsp_heatmap.key
}

output "dataset_s3_uri" {
  description = "Complete S3 URI for the dataset file"
  value       = "s3://${aws_s3_bucket.tsp_results.bucket}/${aws_s3_object.tsp_dataset.key}"
}

output "heatmap_s3_uri" {
  description = "Complete S3 URI for the heatmap file"
  value       = "s3://${aws_s3_bucket.tsp_results.bucket}/${aws_s3_object.tsp_heatmap.key}"
} 
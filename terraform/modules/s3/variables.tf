variable "bucket_name" {
  description = "Name of the S3 bucket for TSP results"
  type        = string
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
}

variable "dataset_file_path" {
  description = "Path to the TSP dataset file"
  type        = string
}

variable "heatmap_file_path" {
  description = "Path to the TSP heatmap file"
  type        = string
} 
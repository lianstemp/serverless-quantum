output "role_arn" {
  description = "ARN of the IAM role"
  value       = aws_iam_role.s3_access_role.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.s3_access_role.name
}

output "policy_arn" {
  description = "ARN of the IAM policy"
  value       = aws_iam_policy.s3_access_policy.arn
}

output "policy_name" {
  description = "Name of the IAM policy"
  value       = aws_iam_policy.s3_access_policy.name
}

output "braket_policy_arn" {
  description = "ARN of the Braket IAM policy"
  value       = aws_iam_policy.braket_access_policy.arn
}

output "braket_policy_name" {
  description = "Name of the Braket IAM policy"
  value       = aws_iam_policy.braket_access_policy.name
}

output "instance_profile_arn" {
  description = "ARN of the instance profile"
  value       = aws_iam_instance_profile.s3_access_instance_profile.arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = aws_iam_instance_profile.s3_access_instance_profile.name
} 
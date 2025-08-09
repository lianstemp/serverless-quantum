# IAM role for accessing S3 bucket
resource "aws_iam_role" "s3_access_role" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = var.assume_role_service
        }
      }
    ]
  })

  lifecycle {
    ignore_changes = [name]
  }

  tags = merge(var.common_tags, {
    Name = "S3 Access Role"
  })
}

# IAM policy for S3 access
resource "aws_iam_policy" "s3_access_policy" {
  name        = var.policy_name
  description = "Policy for accessing TSP results S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.bucket_arn,
          "${var.bucket_arn}/*"
        ]
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "S3 Access Policy"
  })
}

# IAM policy for AWS Braket access
resource "aws_iam_policy" "braket_access_policy" {
  name        = "${var.policy_name}-braket"
  description = "Policy for accessing AWS Braket quantum computing service"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "braket:GetDevice",
          "braket:GetQuantumTask",
          "braket:SearchDevices",
          "braket:SearchQuantumTasks",
          "braket:CreateQuantumTask",
          "braket:CancelQuantumTask",
          "braket:GetDeviceAvailability"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:CreateBucket",
          "s3:GetBucketLocation",
          "s3:GetBucketVersioning",
          "s3:PutBucketVersioning",
          "s3:GetBucketAcl",
          "s3:PutBucketAcl",
          "s3:GetBucketCors",
          "s3:PutBucketCors",
          "s3:GetBucketWebsite",
          "s3:PutBucketWebsite",
          "s3:DeleteBucketWebsite",
          "s3:GetBucketNotification",
          "s3:PutBucketNotification",
          "s3:GetBucketLogging",
          "s3:PutBucketLogging",
          "s3:GetBucketEncryption",
          "s3:PutBucketEncryption",
          "s3:GetBucketPublicAccessBlock",
          "s3:PutBucketPublicAccessBlock",
          "s3:GetBucketPolicyStatus",
          "s3:GetBucketPolicy",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetObjectVersion",
          "s3:DeleteObjectVersion"
        ]
        Resource = [
          "arn:aws:s3:::amazon-braket-*",
          "arn:aws:s3:::amazon-braket-*/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateServiceLinkedRole"
        ]
        Resource = "arn:aws:iam::*:role/aws-service-role/braket.amazonaws.com/AWSServiceRoleForBraket"
        Condition = {
          StringEquals = {
            "iam:AWSServiceName" = "braket.amazonaws.com"
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "events:PutRule",
          "events:PutTargets",
          "events:DeleteRule",
          "events:RemoveTargets"
        ]
        Resource = "arn:aws:events:*:*:rule/QuantumTaskStateChangeRule"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:ListRoles",
          "iam:PassRole"
        ]
        Resource = [
          "arn:aws:iam::*:role/service-role/AmazonBraketServiceRole*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
  
  lifecycle {
    ignore_changes = [name]
  }

  tags = merge(var.common_tags, {
    Name = "AWS Braket Access Policy"
  })
}

# Attach S3 policy to role
resource "aws_iam_role_policy_attachment" "s3_access_attachment" {
  role       = aws_iam_role.s3_access_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# Attach Braket policy to role
resource "aws_iam_role_policy_attachment" "braket_access_attachment" {
  role       = aws_iam_role.s3_access_role.name
  policy_arn = aws_iam_policy.braket_access_policy.arn
}

# Instance profile for EC2 instances (if needed)
resource "aws_iam_instance_profile" "s3_access_instance_profile" {
  name = "${var.role_name}-instance-profile"
  role = aws_iam_role.s3_access_role.name

  tags = merge(var.common_tags, {
    Name = "S3 Access Instance Profile"
  })
} 
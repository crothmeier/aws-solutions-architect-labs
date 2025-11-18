terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  alias  = "source"
  region = var.source_region

  default_tags {
    tags = {
      Environment = var.environment_name
      ManagedBy   = "Terraform"
      Lab         = "12-S3-Replication"
    }
  }
}

provider "aws" {
  alias  = "destination"
  region = var.destination_region

  default_tags {
    tags = {
      Environment = var.environment_name
      ManagedBy   = "Terraform"
      Lab         = "12-S3-Replication"
    }
  }
}

data "aws_caller_identity" "current" {}

# KMS Key for Source Bucket
resource "aws_kms_key" "source" {
  provider                = aws.source
  description             = "KMS key for source S3 bucket encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 10

  tags = {
    Name = "${var.environment_name}-Source-KMS-Key"
  }
}

resource "aws_kms_alias" "source" {
  provider      = aws.source
  name          = "alias/${var.environment_name}-source-key"
  target_key_id = aws_kms_key.source.key_id
}

# KMS Key for Destination Bucket
resource "aws_kms_key" "destination" {
  provider                = aws.destination
  description             = "KMS key for destination S3 bucket encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 10

  tags = {
    Name = "${var.environment_name}-Dest-KMS-Key"
  }
}

resource "aws_kms_alias" "destination" {
  provider      = aws.destination
  name          = "alias/${var.environment_name}-dest-key"
  target_key_id = aws_kms_key.destination.key_id
}

# IAM Role for S3 Replication
resource "aws_iam_role" "replication" {
  provider = aws.source
  name     = "${var.environment_name}-S3-Replication-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "s3.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.environment_name}-Replication-Role"
  }
}

resource "aws_iam_role_policy" "replication" {
  provider = aws.source
  role     = aws_iam_role.replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GetSourceObjectsAndVersions"
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket",
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = [
          aws_s3_bucket.source.arn,
          "${aws_s3_bucket.source.arn}/*"
        ]
      },
      {
        Sid    = "ReplicateObjects"
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags",
          "s3:GetObjectVersionTagging",
          "s3:ObjectOwnerOverrideToBucketOwner"
        ]
        Resource = "${aws_s3_bucket.destination.arn}/*"
      },
      {
        Sid    = "KMSSourceDecrypt"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.source.arn
      },
      {
        Sid    = "KMSDestinationEncrypt"
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:GenerateDataKey"
        ]
        Resource = aws_kms_key.destination.arn
      }
    ]
  })
}

# Source S3 Bucket
resource "aws_s3_bucket" "source" {
  provider = aws.source
  bucket   = "${lower(var.environment_name)}-source-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "${var.environment_name}-Source-Bucket"
  }
}

resource "aws_s3_bucket_versioning" "source" {
  provider = aws.source
  bucket   = aws_s3_bucket.source.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "source" {
  provider = aws.source
  bucket   = aws_s3_bucket.source.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.source.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "source" {
  provider = aws.source
  bucket   = aws_s3_bucket.source.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_accelerate_configuration" "source" {
  provider = aws.source
  bucket   = aws_s3_bucket.source.id
  status   = "Enabled"
}

# Destination S3 Bucket
resource "aws_s3_bucket" "destination" {
  provider = aws.destination
  bucket   = "${lower(var.environment_name)}-destination-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "${var.environment_name}-Destination-Bucket"
  }
}

resource "aws_s3_bucket_versioning" "destination" {
  provider = aws.destination
  bucket   = aws_s3_bucket.destination.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "destination" {
  provider = aws.destination
  bucket   = aws_s3_bucket.destination.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.destination.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "destination" {
  provider = aws.destination
  bucket   = aws_s3_bucket.destination.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Replication Configuration
resource "aws_s3_bucket_replication_configuration" "replication" {
  provider = aws.source
  # Must have bucket versioning enabled first
  depends_on = [aws_s3_bucket_versioning.source]

  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.source.id

  rule {
    id     = "ReplicateAll"
    status = "Enabled"

    filter {}

    destination {
      bucket        = aws_s3_bucket.destination.arn
      storage_class = "STANDARD_IA"

      encryption_configuration {
        replica_kms_key_id = aws_kms_key.destination.arn
      }

      replication_time {
        status = "Enabled"
        time {
          minutes = 15
        }
      }

      metrics {
        status = "Enabled"
        event_threshold {
          minutes = 15
        }
      }
    }

    delete_marker_replication {
      status = "Enabled"
    }

    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }
  }
}

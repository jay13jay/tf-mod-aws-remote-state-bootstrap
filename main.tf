// Remote State S3 Bucket
// Core bucket that stores Terraform state files. The bucket name is provided via the
// `state_bucket_name` variable and is protected against accidental deletion.
resource "aws_s3_bucket" "tf_state" {
    // Bucket name supplied by the caller
    bucket        = var.state_bucket_name
    // Prevent accidental removal of state data
    force_destroy = false

  lifecycle {
      // Ensure the bucket cannot be destroyed via Terraform
      prevent_destroy = true
  }

  tags = {
    Purpose = "Terraform remote state"
    Owner   = var.owner_tag
  }
}

// Block all public access to the remote state bucket
resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

// Enable versioning so prior state snapshots are retained
// Enable versioning so prior state snapshots are retained
resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

// Server‑side encryption (AES‑256) for all objects in the bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

// Enforce bucket ownership to avoid ACL‑related permission issues
resource "aws_s3_bucket_ownership_controls" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

// IAM policy that denies any non‑TLS (insecure) requests to the bucket
data "aws_iam_policy_document" "ssl_only" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.tf_state.arn,
      "${aws_s3_bucket.tf_state.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

// Attach the SSL‑only policy to the bucket
resource "aws_s3_bucket_policy" "ssl_only" {
  bucket = aws_s3_bucket.tf_state.id
  policy = data.aws_iam_policy_document.ssl_only.json
}

// Optional lifecycle rule to expire old object versions
resource "aws_s3_bucket_lifecycle_configuration" "versions" {
  count  = var.enable_version_expiration ? 1 : 0
  bucket = aws_s3_bucket.tf_state.id

  rule {
    id     = "expire-old-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_days
    }
  }
}

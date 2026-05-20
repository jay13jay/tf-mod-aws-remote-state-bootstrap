// AWS region where the remote state bucket will be created
// AWS region where the remote state bucket will be created
variable "aws_region" {
  type = string
}

// Name of the S3 bucket that will store Terraform state
variable "state_bucket_name" {
  type = string
}

// Tag value used to identify the bucket owner
variable "owner_tag" {
  type = string
}

// Whether to enable lifecycle rule that expires old object versions
variable "enable_version_expiration" {
  type    = bool
  default = false
}

// Number of days after which non‑current versions are expired (if enabled)
variable "noncurrent_version_days" {
  type    = number
  default = 90
}

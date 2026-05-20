// Terraform Remote State Bootstrap Module Outputs
// This file defines the public outputs for the module, exposing the S3 bucket
// used to store Terraform state. Agents can reference these outputs to locate
// the bucket name and ARN for further configuration or cross‑module usage.

output "bucket_name" {
    // Name of the S3 bucket
    value = aws_s3_bucket.tf_state.bucket
}

// The ARN of the S3 bucket that stores the remote state.
output "bucket_arn" {
    // ARN of the S3 bucket
    value = aws_s3_bucket.tf_state.arn
}

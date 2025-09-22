
output "bucket_name" {
  value       = aws_s3_bucket.this.id
  description = "Name of the S3 bucket hosting the redirect objects."
}

output "website_endpoint" {
  value       = aws_s3_bucket.this.website_endpoint
  description = "S3 static website endpoint."
}

output "redirect_keys" {
  description = "The list of redirect keys created."
  value       = keys(var.redirects)
}

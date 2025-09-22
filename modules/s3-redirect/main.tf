
terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# Bucket to host "zero-length" redirect objects
resource "aws_s3_bucket" "this" {
  bucket = var.domain
  tags   = var.tags
}

# Allow public reads via bucket policy (website hosting requires it)
# NOTE: For stricter security, front this with CloudFront and OAC instead.
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

data "aws_iam_policy_document" "public_read" {
  statement {
    sid     = "PublicReadGetObject"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      "${aws_s3_bucket.this.arn}/*"
    ]
    principals {
      type        = "AWS"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.public_read.json
}

# Static website config (needed for website_redirect on objects)
resource "aws_s3_bucket_website_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  index_document {
    suffix = var.index_suffix
  }

  error_document {
    key = var.error_key
  }
}

# A single empty file to use as source for website_redirect objects
resource "local_file" "zero" {
  filename = "${path.module}/zero.file"
  content  = ""
}

# Create one object per redirect rule (key -> target URL)
resource "aws_s3_object" "redirects" {
  for_each = var.redirects

  bucket = aws_s3_bucket.this.id
  key    = each.key

  source          = local_file.zero.filename
  etag            = filemd5(local_file.zero.filename)
  content_type    = "text/plain"
  website_redirect = each.value
}

# Optional: Route53 record (CNAME) to the S3 website endpoint
data "aws_route53_zone" "this" {
  count = var.create_dns_record ? 1 : 0
  name  = var.hosted_zone_name
}

resource "aws_route53_record" "cname" {
  count   = var.create_dns_record ? 1 : 0
  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = var.domain
  type    = "CNAME"
  ttl     = var.dns_ttl
  records = [aws_s3_bucket.this.website_endpoint]
}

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


# s3-redirect (Terraform module)

Create an S3 static-website bucket that serves zero-length objects whose `website_redirect` points to target URLs.
Useful for shortlinks and HTTP→URL redirects.

## Features
- S3 bucket with website hosting
- Creates one object per redirect rule (`key` → `target URL`)
- Optional Route53 CNAME record to the website endpoint
- Sensible defaults and tags

## Inputs
- `domain` (string, required): Bucket name, typically your FQDN (e.g., `links.example.com`)
- `redirects` (map(string)): `{ "path": "https://target" }`
- `index_suffix` (string): Default `index.html`
- `error_key` (string): Default `error.html`
- `create_dns_record` (bool): Default `false`
- `hosted_zone_name` (string): Required if `create_dns_record` is `true`
- `dns_ttl` (number): Default `60`
- `tags` (map(string)): Optional tags

## Outputs
- `bucket_name`
- `website_endpoint`
- `redirect_keys`

## Example

```hcl
module "s3_redirect" {
  source = "../../modules/s3-redirect"

  domain = "rdir.ovh"
  redirects = {
    "dmlf"             = "https://github.com/dmlf"
  }

  create_dns_record = true
  hosted_zone_name  = "rdir.ovh."

  tags = {
    project = "test-redirects"
    owner   = "infra"
  }
}
```

> **Security note**: S3 website hosting requires public read access. For stricter setups,
> place CloudFront in front with an Origin Access Control (OAC) and move the redirects
> to CloudFront Functions or Lambda@Edge. This module keeps it simple and public.

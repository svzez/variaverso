terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.23.0"
    }
  }
  backend "s3" {
    bucket         = "svzez-state-files"
    key            = "variaverso/svzez-com.tfstate"
    region         = "ca-central-1"
    encrypt        = true
  }
}

resource "aws_s3_bucket" "svzez_com" {
  bucket = "svzez.com"
  region = "ca-central-1"

  tags = {
    Name        = "svzez.com"
    ManagedBy   = "terraform"
    Environment = "production"
  }
}

resource "aws_s3_bucket_website_configuration" "svzez_com" {
  bucket = aws_s3_bucket.svzez_com.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_public_access_block" "svzez_com" {
  bucket = aws_s3_bucket.svzez_com.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

data "aws_iam_policy_document" "svzez_com_public_read" {
  statement {
    sid    = "PublicReadGetObject"
    effect = "Allow"
    
    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.svzez_com.arn}/*"
    ]
  }
}

# 5. Attach the Policy to the Bucket
resource "aws_s3_bucket_policy" "svzez_com" {
  bucket = aws_s3_bucket.svzez_com.id
  policy = data.aws_iam_policy_document.svzez_com_public_read.json
  depends_on = [aws_s3_bucket_public_access_block.svzez_com]
}

# 6. (Optional) Upload a sample index.html
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "index.html"
  source       = "./index.html"
  content_type = "text/html"
  # Forces update when the file content changes
  source_hash  = filemd5("./index.html")
}

resource "aws_s3_object" "style" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "style.css"
  source       = "./style.css"
  content_type = "text/css"
  source_hash  = filemd5("./style.css")
}

resource "aws_s3_object" "robots" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "robots.txt"
  source       = "./robots.txt"
  content_type = "text/plain; charset=utf-8"
  source_hash  = filemd5("./robots.txt")
}

resource "aws_s3_object" "sitemap" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "sitemap.xml"
  source       = "./sitemap.xml"
  content_type = "application/xml"
  source_hash  = filemd5("./sitemap.xml")
}

resource "aws_s3_object" "llms" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "llms.txt"
  source       = "./llms.txt"
  content_type = "text/plain; charset=utf-8"
  source_hash  = filemd5("./llms.txt")
}

resource "aws_s3_object" "humans" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "humans.txt"
  source       = "./humans.txt"
  content_type = "text/plain; charset=utf-8"
  source_hash  = filemd5("./humans.txt")
}

resource "aws_s3_object" "running_index" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "running/index.html"
  source       = "./running/index.html"
  content_type = "text/html"
  source_hash  = filemd5("./running/index.html")
}

resource "aws_s3_object" "running_half_marathon" {
  bucket       = aws_s3_bucket.svzez_com.id
  key          = "running/half-marathon.html"
  source       = "./running/half-marathon.html"
  content_type = "text/html"
  source_hash  = filemd5("./running/half-marathon.html")
}

output "website_endpoint" {
  description = "The public URL of the website"
  value       = "http://${aws_s3_bucket_website_configuration.svzez_com.website_endpoint}"
}
terraform {
  required_version = ">= 1.10"
  required_providers { aws = { source = "hashicorp/aws", version = ">= 5.0" } }
}

provider "aws" { region = "ap-south-1" }

variable "budget_email" { type = string }

data "aws_caller_identity" "me" {}

# --- remote state bucket ---
resource "aws_s3_bucket" "tfstate" {
  bucket = "tfstate-${data.aws_caller_identity.me.account_id}-ai-infra-lab"
}
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- budget alarm ---
resource "aws_budgets_budget" "lab" {
  name         = "ai-infra-lab"
  budget_type  = "COST"
  limit_amount = "10"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_email]
  }
}

output "state_bucket" { value = aws_s3_bucket.tfstate.bucket }
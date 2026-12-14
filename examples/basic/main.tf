# Example: a report-only tag policy attached to one pilot account.
# All IDs and domains are placeholders. Keep your real values in a private repo.

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.22, < 7.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "pilot_account_id" {
  description = "Account to attach the policy to first."
  type        = string
  default     = "111111111111"
}

locals {
  # Resource types where required keys count towards compliance reports and Terraform plan checks.
  required_on = ["ec2:ALL_SUPPORTED", "rds:ALL_SUPPORTED", "s3:ALL_SUPPORTED", "lambda:function", "logs:log-group"]
}

module "tagging" {
  source = "../../modules/tag-policy"

  name        = "tagging-standard"
  description = "Organization tagging standard (report only)"

  tags = {
    # Required, restricted values
    ProdNonProd = { values = ["prod", "non-prod"], report_required_for = local.required_on }
    Owner       = { values = ["*@example.org"], report_required_for = local.required_on }
    ManagedBy   = { values = ["terraform", "cloudformation", "manual"], report_required_for = local.required_on }

    # Required, free-form values
    Environment = { report_required_for = local.required_on }
    Purpose     = { report_required_for = local.required_on }

    # Optional: only the key spelling is governed
    CostCenter = {}
  }

  target_ids = [var.pilot_account_id]
}

output "tag_policy_json" {
  value = module.tagging.content
}

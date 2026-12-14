# Runs offline: `terraform test` from modules/tag-policy. No AWS credentials needed.
mock_provider "aws" {}

variables {
  name = "test"
  tags = {
    Owner = {
      values              = ["*@example.org"]
      report_required_for = ["ec2:ALL_SUPPORTED"]
    }
    Environment = {}
    ProdNonProd = {
      values       = ["prod", "non-prod"]
      enforced_for = ["ec2:ALL_SUPPORTED"]
    }
  }
  target_ids = ["ou-abcd-11111111", "123456789012"]
}

run "generates_expected_policy" {
  command = plan

  assert {
    condition     = jsondecode(output.content).tags.Owner.tag_key["@@assign"] == "Owner"
    error_message = "tag_key must keep the exact key spelling."
  }

  assert {
    condition     = jsondecode(output.content).tags.Owner.report_required_tag_for["@@assign"] == ["ec2:ALL_SUPPORTED"]
    error_message = "report_required_tag_for not emitted."
  }

  assert {
    condition     = !contains(keys(jsondecode(output.content).tags.Environment), "tag_value")
    error_message = "A key without values must be free-form (no tag_value)."
  }

  assert {
    condition     = !contains(keys(jsondecode(output.content).tags.Owner), "enforced_for")
    error_message = "enforced_for must be omitted when empty (report-only)."
  }

  assert {
    condition     = jsondecode(output.content).tags.ProdNonProd.enforced_for["@@assign"] == ["ec2:ALL_SUPPORTED"]
    error_message = "enforced_for not emitted."
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.this) == 2
    error_message = "Expected one attachment per target."
  }
}

run "rejects_reserved_prefix" {
  command = plan

  variables {
    tags = { "aws:foo" = {} }
  }

  expect_failures = [var.tags]
}

run "rejects_double_wildcard" {
  command = plan

  variables {
    tags = { Owner = { values = ["*@*.org"] } }
  }

  expect_failures = [var.tags]
}

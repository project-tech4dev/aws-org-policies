locals {
  # Tag policy syntax: https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_example-tag-policies.html
  # Optional sections are only emitted when set, so a key with no values stays free-form.
  content = jsonencode({
    tags = { for key, t in var.tags : key => merge(
      { tag_key = { "@@assign" = key } },
      t.values == null ? {} : { tag_value = { "@@assign" = t.values } },
      length(t.enforced_for) == 0 ? {} : { enforced_for = { "@@assign" = t.enforced_for } },
      length(t.report_required_for) == 0 ? {} : { report_required_tag_for = { "@@assign" = t.report_required_for } },
    ) }
  })

  # AWS Organizations quota for tag policy documents.
  max_policy_size = 10000
}

resource "aws_organizations_policy" "this" {
  name        = var.name
  description = var.description
  type        = "TAG_POLICY"
  content     = local.content
  tags        = var.policy_tags

  lifecycle {
    precondition {
      condition     = length(local.content) <= local.max_policy_size
      error_message = "Tag policy is ${length(local.content)} characters; the AWS limit is ${local.max_policy_size}."
    }
  }
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = var.target_ids

  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}

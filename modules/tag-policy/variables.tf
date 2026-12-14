variable "name" {
  description = "Name of the tag policy in AWS Organizations."
  type        = string
}

variable "description" {
  description = "Description of the tag policy."
  type        = string
  default     = "Managed by Terraform"
}

variable "tags" {
  description = <<-EOT
    Tag keys to govern, keyed by the exact spelling (case) the key must use.
      values              - allowed values; null (default) means any value. One '*' wildcard per value is allowed, e.g. "*@example.org".
      enforced_for        - resource types where non-compliant values are BLOCKED, e.g. ["ec2:ALL_SUPPORTED"]. Empty = report only.
      report_required_for - resource types where the key is REQUIRED for compliance reports and for
                            Terraform plan checks (AWS provider >= 6.22 with tag_policy_compliance set).
  EOT
  type = map(object({
    values              = optional(list(string))
    enforced_for        = optional(list(string), [])
    report_required_for = optional(list(string), [])
  }))

  validation {
    condition     = alltrue([for k in keys(var.tags) : can(regex("^[\\p{L}\\p{N} _.:/=+@-]{1,128}$", k)) && !startswith(lower(k), "aws:")])
    error_message = "Tag keys must be 1-128 valid tag characters and must not start with the reserved 'aws:' prefix."
  }

  validation {
    condition     = alltrue(flatten([for t in var.tags : [for v in coalesce(t.values, []) : length(v) <= 256 && length(regexall("\\*", v)) <= 1]]))
    error_message = "Each allowed value must be at most 256 characters and contain at most one '*' wildcard."
  }
}

variable "target_ids" {
  description = "IDs of the roots, OUs or accounts to attach the policy to. Empty = create the policy without attaching it."
  type        = set(string)
  default     = []
}

variable "policy_tags" {
  description = "Tags to put on the policy object itself."
  type        = map(string)
  default     = {}
}

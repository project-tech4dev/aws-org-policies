# tag-policy

Creates an AWS Organizations **tag policy** from a simple map and attaches it to roots, OUs or accounts.

```hcl
module "tagging" {
  source = "git::https://github.com/<org>/aws-org-policies.git//modules/tag-policy?ref=<commit-sha>"

  name = "tagging-standard"
  tags = {
    Owner       = { values = ["*@example.org"], report_required_for = ["ec2:ALL_SUPPORTED"] }
    Environment = { report_required_for = ["ec2:ALL_SUPPORTED"] } # free-form value
    ProdNonProd = { values = ["prod", "non-prod"] }
  }
  target_ids = ["ou-xxxx-xxxxxxxx"]
}
```

Pin `ref` to a commit SHA, not a tag or branch: tags can be moved.

## What a tag policy can and can't do

| Field | Effect |
|---|---|
| map key | The exact spelling (case) of the tag key. Wrong case is reported as non-compliant. |
| `values` | Allowed values. One `*` wildcard per value. Omit for free-form. |
| `enforced_for` | For these resource types, tagging calls with a non-compliant value are **rejected**. Empty = report only. |
| `report_required_for` | The key is required on these resource types in compliance reports, and Terraform (AWS provider >= 6.22, `tag_policy_compliance = "error"`) fails the plan when it is missing. |

A tag policy **never blocks a resource that is missing a tag** from being created through the console or API. Use a service control policy for that.

## Testing

`terraform test` runs offline with a mocked provider.

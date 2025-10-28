resource "azurerm_policy_definition" "allowed_locations" {
  name         = "allowed-locations-policy"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Allowed Locations"

  policy_rule = <<POLICY_RULE
{
  "if": {
    "not": {
      "field": "location",
      "in": ["eastus", "westeurope"]
    }
  },
  "then": {
    "effect": "Deny"
  }
}
POLICY_RULE
}

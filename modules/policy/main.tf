resource "azurerm_policy_definition" "this" {
  name         = var.policy_name
  policy_type  = var.policy_type
  mode         = var.policy_mode
  display_name = var.policy_display_name
  description  = var.policy_description

  policy_rule = var.policy_rule
  metadata    = var.policy_metadata
}

resource "azurerm_policy_assignment" "this" {
  name                 = var.assignment_name
  display_name         = var.assignment_display_name
  policy_definition_id = var.policy_definition_id
  scope                = var.scope
  description          = var.assignment_description
  location             = var.location
}

variable "policy_name" {
  type        = string
  description = "The name of the policy definition"
}

variable "policy_type" {
  type        = string
  description = "The type of the policy definition (e.g., Custom, BuiltIn)"
  default     = "Custom"
}

variable "policy_mode" {
  type        = string
  description = "The policy mode (e.g., All, Indexed)"
  default     = "All"
}

variable "policy_display_name" {
  type        = string
  description = "The display name for the policy definition"
}

variable "policy_description" {
  type        = string
  description = "A description for the policy definition"
}

variable "policy_rule" {
  type        = string
  description = "The JSON policy rule as a string"
}

variable "policy_metadata" {
  type        = string
  description = "The JSON metadata as a string"
  default     = "{}"
}

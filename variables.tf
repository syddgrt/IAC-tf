# -------------------------------
# Variables
# -------------------------------

variable "admin_password" {
  description = "Admin password for VM"
  type        = string
  sensitive   = true
}

variable "auto_shutdown_time" {
  description = "Auto-shutdown time (HH:mm)"
  type        = string
  default     = "22:00"
}

variable "allowed_vm_sizes" {
  description = "Allowed VM sizes"
  type        = list(string)
  default     = ["Standard_B1s", "Standard_B1ms", "Standard_B2s"]
}
provider "azurerm" {
  features {}
}

# -------------------------------
# Storage Account
# -------------------------------

resource "azurerm_storage_account" "storage" {
  name                     = "trialstorageacc456987"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# -------------------------------
# Network Security Group
# -------------------------------

resource "azurerm_network_security_group" "nsg" {
  name                = "TrialNSG456987"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# -------------------------------
# Virtual Network + Subnet
# -------------------------------

resource "azurerm_virtual_network" "vnet" {
  name                = "TrialVnet456987"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "subnet" {
  name                 = "TrialSubnet456987"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.0.0/24"]
}

# -------------------------------
# NIC
# -------------------------------

resource "azurerm_network_interface" "nic" {
  name                = "TrialNic456987"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

# -------------------------------
# Virtual Machine
# -------------------------------

resource "azurerm_windows_virtual_machine" "vm" {
  name                  = "TrialVm456987"
  resource_group_name   = azurerm_resource_group.rg.name
  location              = azurerm_resource_group.rg.location
  size                  = "Standard_B1s"
  admin_username        = "azureuser"
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }
}

# -------------------------------
# Auto-Shutdown (via DevTest Lab Schedule)
# -------------------------------

resource "azurerm_dev_test_schedule" "auto_shutdown" {
  name                = "shutdown-computevm-TrialVm456987"
  lab_name            = "myLab" # ⚠️ Needs an existing DevTest Lab
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  daily_recurrence {
    time = var.auto_shutdown_time
  }

  time_zone_id = "Singapore Standard Time"
  notification_settings {
    # No 'enabled' attribute; leave block empty or add supported attributes if needed
  }
  task_type         = "ComputeVmShutdownTask"
  status            = "Enabled"
}

# -------------------------------
# Policy (Allowed VM sizes)
# -------------------------------

resource "azurerm_policy_definition" "allowed_vm_sizes" {
  name         = "allowed-vm-sizes"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Allowed VM sizes"

  policy_rule = <<POLICY
{
  "if": {
    "allOf": [
      {
        "field": "type",
        "equals": "Microsoft.Compute/virtualMachines"
      },
      {
        "not": {
          "field": "Microsoft.Compute/virtualMachines/sku.name",
          "in": ${jsonencode(var.allowed_vm_sizes)}
        }
      }
    ]
  },
  "then": {
    "effect": "deny"
  }
}
POLICY
}

resource "azurerm_policy_assignment" "vm_size_assignment" {
  name                 = "vm-size-restriction"
  scope                = azurerm_resource_group.rg.id
  policy_definition_id = azurerm_policy_definition.allowed_vm_sizes.id
}

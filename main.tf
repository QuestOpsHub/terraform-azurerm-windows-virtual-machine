#-----------
# Public IP
#-----------
resource "azurerm_public_ip" "public_ip" {
  count               = var.enable_public_ip_address == true ? 1 : 0
  name                = "eip-${var.windows_virtual_machine_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = var.allocation_method
  sku                 = try(var.public_ip_sku, "Basic")
  sku_tier            = try(var.public_ip_sku_tier, "Regional")

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
    ]
  }
}

#-------------------
# Network Interface
#-------------------
resource "azurerm_network_interface" "network_interface" {
  name                = "nic-${var.windows_virtual_machine_name}"
  resource_group_name = var.resource_group_name
  location            = var.location

  dynamic "ip_configuration" {
    for_each = try(var.ip_configuration, null) != null ? [var.ip_configuration] : []
    content {
      name                                               = "${ip_configuration.value.name}-${var.windows_virtual_machine_name}"
      gateway_load_balancer_frontend_ip_configuration_id = lookup(ip_configuration.value, "gateway_load_balancer_frontend_ip_configuration_id", null)
      subnet_id                                          = ip_configuration.value.private_ip_address_version == "IPv4" ? var.subnet_id : null
      private_ip_address_version                         = lookup(ip_configuration.value, "private_ip_address_version", "IPv4")
      private_ip_address_allocation                      = ip_configuration.value.private_ip_address_allocation
      public_ip_address_id                               = var.enable_public_ip_address == true ? azurerm_public_ip.public_ip.0.id : null
      primary                                            = lookup(ip_configuration.value, "primary", true)
      private_ip_address                                 = ip_configuration.value.private_ip_address_allocation == "Static" ? ip_configuration.value.private_ip_address : null
    }
  }

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
    ]
  }
}

#-------------------------
# Windows Virtual Machine
#-------------------------
resource "azurerm_windows_virtual_machine" "windows_virtual_machine" {
  name                  = var.windows_virtual_machine_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  size                  = var.size
  license_type          = try(var.license_type, null)
  network_interface_ids = [azurerm_network_interface.network_interface.id]

  dynamic "os_disk" {
    for_each = try(var.os_disk, null) != null ? [var.os_disk] : []
    content {
      caching              = os_disk.value.caching
      storage_account_type = os_disk.value.storage_account_type
      disk_size_gb         = os_disk.value.disk_size_gb
      name                 = "osdisk-${var.windows_virtual_machine_name}"
    }
  }

  allow_extension_operations = try(var.allow_extension_operations, true)
  custom_data                = try(var.custom_data, null)
  edge_zone                  = try(var.edge_zone, null)

  dynamic "identity" {
    for_each = try(var.identity.type, null) != null ? [var.identity.type] : []
    content {
      type         = var.identity.type
      identity_ids = var.identity.type == "UserAssigned" || var.identity.type == "SystemAssigned, UserAssigned" ? var.identity.identity_ids : null
    }
  }

  provision_vm_agent = try(var.provision_vm_agent, true)
  source_image_id    = try(var.source_image_id, null)

  dynamic "source_image_reference" {
    for_each = try(var.source_image_reference, null) != null ? [var.source_image_reference] : []
    content {
      publisher = source_image_reference.value.publisher
      offer     = source_image_reference.value.offer
      sku       = source_image_reference.value.sku
      version   = source_image_reference.value.version
    }
  }

  user_data = try(var.user_data, null)
  zone      = try(var.zone, null)

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
    ]
  }
}

#---------------
# Managed Disks
#---------------
resource "azurerm_managed_disk" "managed_disk" {
  for_each             = var.managed_disk
  name                 = "${each.key}-${var.windows_virtual_machine_name}"
  location             = azurerm_windows_virtual_machine.windows_virtual_machine.location
  resource_group_name  = azurerm_windows_virtual_machine.windows_virtual_machine.resource_group_name
  storage_account_type = each.value.storage_account_type
  create_option        = each.value.create_option
  disk_size_gb         = each.value.disk_size_gb

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
    ]
  }
}

#--------------------
# VM Disk Attachment
#--------------------
resource "azurerm_virtual_machine_data_disk_attachment" "vm_disk_attachment" {
  for_each           = var.managed_disk
  managed_disk_id    = azurerm_managed_disk.managed_disk[each.key].id
  virtual_machine_id = azurerm_windows_virtual_machine.windows_virtual_machine.id
  lun                = each.value.lun
  caching            = each.value.caching
}
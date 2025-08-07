resource "azurerm_resource_group" "Doc-rg" {
  name     = "Docker-rg"
  location = "West Europe"
}

resource "azurerm_virtual_network" "Doc-net" {
  name                = "Docker-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.Doc-rg.location
  resource_group_name = azurerm_resource_group.Doc-rg.name
}

resource "azurerm_subnet" "doc-subnet" {
  name                 = "Docker-subnet"
  resource_group_name  = azurerm_resource_group.Doc-rg.name
  virtual_network_name = azurerm_virtual_network.Doc-net.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_public_ip" "Doc-pip" {
  name                = "doc-public-ip"
  location            = azurerm_resource_group.Doc-rg.location
  resource_group_name = azurerm_resource_group.Doc-rg.name
  allocation_method   = "Dynamic"
  sku                 = "Basic"
}
resource "azurerm_network_interface" "doc-nic" {
  name                = "Docker-nic"
  location            = azurerm_resource_group.Doc-rg.location
  resource_group_name = azurerm_resource_group.Doc-rg.name



  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.doc-subnet.id
    public_ip_address_id          = azurerm_public_ip.Doc-pip.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "doc-vm" {
  name                            = "Docker-vm"
  resource_group_name             = azurerm_resource_group.Doc-rg.name
  location                        = azurerm_resource_group.Doc-rg.location
  size                            = "Standard_F2"
  admin_username                  = "adminuser"
  admin_password                  = "King@1234567"
  disable_password_authentication = "true"
  network_interface_ids = [
    azurerm_network_interface.doc-nic.id,
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("${path.module}/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
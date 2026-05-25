resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_resource_group" "rg2" {
  name     = var.resource_group_name2
  location = var.location2
}

# =========================
# App Service Plan
# =========================

resource "azurerm_service_plan" "app_service_plan_cus" {
  name                = "asp-cus-lab"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  os_type  = "Linux"
  sku_name = "B1"
}

resource "azurerm_service_plan" "app_service_plan_ncus" {
  name                = "asp-ncus-lab"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name

  os_type  = "Linux"
  sku_name = "B1"
}

# =========================
# App Service / Web App
# =========================

resource "azurerm_linux_web_app" "web_app_cus" {
  name                = "paulapp-cus-lab"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.app_service_plan_cus.id

  site_config {
    application_stack {
      dotnet_version = "8.0"
    }
  }
}

resource "azurerm_linux_web_app" "web_app_ncus" {
  name                = "paulapp-ncus-lab"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
  service_plan_id     = azurerm_service_plan.app_service_plan_ncus.id

  site_config {
    application_stack {
      dotnet_version = "8.0"
    }
  }
}

# =========================
# Front Door Configuration 
# =========================

resource "azurerm_cdn_frontdoor_profile" "fd_profile" {
  name                = "fd_profile_lab"
  resource_group_name = azurerm_resource_group.rg.name
  sku_name            = "Standard_AzureFrontDoor"
}

resource "azurerm_cdn_frontdoor_endpoint" "fd_endpoint" {
  name                     = "paulapp-lab"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id
}

resource "azurerm_cdn_frontdoor_origin_group" "fd_origin_group" {
  name                     = "backend-origin-group"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id

  load_balancing {}
}

resource "azurerm_cdn_frontdoor_origin" "fd_origin_cus" {
  name                          = "appservice-cus-origin"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.fd_origin_group.id
  enabled                       = true

  host_name          = azurerm_linux_web_app.web_app_cus.default_hostname
  origin_host_header = azurerm_linux_web_app.web_app_cus.default_hostname
  
  priority = 1
  weight   = 1000

  certificate_name_check_enabled = true
}

resource "azurerm_cdn_frontdoor_origin" "fd_origin_ncus" {
  name                          = "appservice-ncus-origin"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.fd_origin_group.id
  enabled                       = true

  host_name          = azurerm_linux_web_app.web_app_ncus.default_hostname
  origin_host_header = azurerm_linux_web_app.web_app_ncus.default_hostname

  priority = 1
  weight   = 1000

  certificate_name_check_enabled = true
}


resource "azurerm_cdn_frontdoor_route" "fd_route" {
  name                          = "default-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.fd_endpoint.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.fd_origin_group.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.fd_origin_cus.id,azurerm_cdn_frontdoor_origin.fd_origin_ncus.id ]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  link_to_default_domain = true
}
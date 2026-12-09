mock_provider "azurerm" {}

run "consumption_http_app" {
  command = plan

  variables {
    tags                = { Application = "Example", Environment = "test", Owner = "Platform" }
    resource_group_name = "rg-example"
    location            = "eastus"
    environment_name    = "cae-example"
    app_name            = "ca-example"
    image               = "example.org/web:v1"
    target_port         = 8080
  }

  assert {
    condition     = azurerm_container_app_environment.this.tags == var.tags && azurerm_container_app.this.tags == var.tags
    error_message = "The app and its environment must both have the workload tags."
  }

  assert {
    condition = (
      one(azurerm_container_app_environment.this.workload_profile).workload_profile_type == "Consumption" &&
      azurerm_container_app.this.workload_profile_name == "Consumption" &&
      one(azurerm_container_app.this.template).min_replicas == 0 &&
      one(azurerm_container_app.this.template).max_replicas == 1
    )
    error_message = "The HTTP app must scale between zero and one replica on Consumption."
  }

  assert {
    condition = (
      one(one(azurerm_container_app.this.template).container).image == var.image &&
      one(azurerm_container_app.this.ingress).external_enabled &&
      !one(azurerm_container_app.this.ingress).allow_insecure_connections &&
      one(azurerm_container_app.this.ingress).target_port == var.target_port
    )
    error_message = "HTTPS ingress must target the supplied image and container port."
  }
}

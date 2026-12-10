run "deployed_topology" {
  command = plan

  assert {
    condition = alltrue([
      for role, vnet in data.azapi_resource.vnet :
      vnet.output.properties.provisioningState == "Succeeded" &&
      contains(vnet.output.properties.addressSpace.addressPrefixes, local.networks[role].cidr)
    ])
    error_message = "Expected all three deployed VNets with their assigned address ranges."
  }

  assert {
    condition = anytrue([
      for subnet in data.azapi_resource.vnet["workload"].output.properties.subnets :
      subnet.name == "workload" && contains(concat(
        try(subnet.properties.addressPrefixes, []),
        [try(subnet.properties.addressPrefix, "")]
      ), "10.20.1.0/24")
    ])
    error_message = "Expected the workload subnet at 10.20.1.0/24."
  }

  assert {
    condition = alltrue(flatten([
      for role, vnet in data.azapi_resource.vnet : [
        for target in(role == "connectivity" ? ["management", "workload"] : ["connectivity"]) :
        anytrue([
          for peer in vnet.output.properties.virtualNetworkPeerings :
          peer.name == "${role}-to-${target}" &&
          lower(peer.properties.remoteVirtualNetwork.id) == lower(data.azapi_resource.vnet[target].id) &&
          peer.properties.peeringState == "Connected" && peer.properties.allowVirtualNetworkAccess
        ])
      ]
    ]))
    error_message = "Expected four connected, access-enabled peerings between the hub and its spokes."
  }

  assert {
    condition = alltrue([
      for source, target in { management = "workload", workload = "management" } :
      alltrue([
        for peer in data.azapi_resource.vnet[source].output.properties.virtualNetworkPeerings :
        lower(peer.properties.remoteVirtualNetwork.id) != lower(data.azapi_resource.vnet[target].id)
      ])
    ])
    error_message = "The two spokes must not peer directly."
  }
}

targetScope = 'resourceGroup'

// General parameters

@description('Azure region for network resources')
param location string = 'switzerlandnorth'

// Operational Technology (OT) network parameters

@description('Name of the Operational Technology (OT) virtual network')
param otVnetName string = 'vnet-ot'

@description('IPv4 address space of the Operational Technology (OT) virtual network')
param otAddressSpace string = '10.10.0.0/16'

@description('Name of the Operational Technology (OT) devices subnet')
param otDevicesSubnetName string = 'snet-devices'

@description('IPv4 address range of the Operational Technology (OT) devices subnet')
param otDevicesSubnetAddressPrefix string = '10.10.1.0/24'

// Information Technology (IT) network parameters

@description('Name of the Information Technology (IT) virtual network')
param itVnetName string = 'vnet-it'

@description('IPv4 address space of the Information Technology (IT) virtual network')
param itAddressSpace string = '10.20.0.0/16'

@description('Name of the Information Technology (IT) apron subnet')
param itApronSubnetName string = 'snet-apron'

@description('IPv4 address range of the Information Technology (IT) apron subnet')
param itApronSubnetAddressPrefix string = '10.20.1.0/24'

// Network security parameters

@description('Name of the network security group for the apron subnet')
param itApronNsgName string = 'nsg-apron'

// Network peering parameters

@description('Name of the peering from OT to IT')
param otToItPeeringName string = 'peer-ot-to-it'

@description('Name of the peering from IT to OT')
param itToOtPeeringName string = 'peer-it-to-ot'

// Variables

var apronGatewayPort = '8080'

// Operational Technology (OT) network resources

resource otVnet 'Microsoft.Network/virtualNetworks@2026-03-01' = {
  name: otVnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        otAddressSpace
      ]
    }
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
  }
}

resource otDevicesSubnet 'Microsoft.Network/virtualNetworks/subnets@2026-03-01' = {
  parent: otVnet
  name: otDevicesSubnetName
  properties: {
    addressPrefixes: [
      otDevicesSubnetAddressPrefix
    ]
    defaultOutboundAccess: false
    privateEndpointNetworkPolicies: 'Disabled'
  }
}

// Information Technology (IT) network resources

resource itVnet 'Microsoft.Network/virtualNetworks@2026-03-01' = {
  name: itVnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        itAddressSpace
      ]
    }
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
  }
}

resource itApronSubnet 'Microsoft.Network/virtualNetworks/subnets@2026-03-01' = {
  parent: itVnet
  name: itApronSubnetName
  properties: {
    addressPrefixes: [
      itApronSubnetAddressPrefix
    ]
    defaultOutboundAccess: false
    networkSecurityGroup: {
      id: itApronNsg.id
    }
    privateEndpointNetworkPolicies: 'Disabled'
  }
}

// Network security resources

resource itApronNsg 'Microsoft.Network/networkSecurityGroups@2026-03-01' = {
  name: itApronNsgName
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-OtDevices-Http'
        properties: {
          description: 'Allows inbound TCP traffic on port ${apronGatewayPort} from the Operational Technology (OT) devices subnet to the Apron Gateway for device integration.'
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: otDevicesSubnetAddressPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: apronGatewayPort
        }
      }
      {
        name: 'Deny-Other-Http'
        properties: {
          description: 'Denies inbound TCP traffic on port ${apronGatewayPort} from all sources not explicitly allowed by higher-priority rules.'
          priority: 110
          direction: 'Inbound'
          access: 'Deny'
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: apronGatewayPort
        }
      }
      {
        name: 'Deny-Ot-Other'
        properties: {
          description: 'Denies all other inbound traffic from the Operational Technology (OT) network to the Apron subnet.'
          priority: 120
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: otAddressSpace
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

// Network peering resources

resource otToItPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2026-03-01' = {
  parent: otVnet
  name: otToItPeeringName
  properties: {
    remoteVirtualNetwork: {
      id: itVnet.id
    }
    peerCompleteVnets: true
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
    doNotVerifyRemoteGateways: false
    enableOnlyIPv6Peering: false
  }
  dependsOn: [
    otDevicesSubnet
    itApronSubnet
  ]
}

resource itToOtPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2026-03-01' = {
  parent: itVnet
  name: itToOtPeeringName
  properties: {
    remoteVirtualNetwork: {
      id: otVnet.id
    }
    peerCompleteVnets: true
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
    doNotVerifyRemoteGateways: false
    enableOnlyIPv6Peering: false
  }
  dependsOn: [
    otToItPeering
  ]
}

// Outputs

@description('Resource ID of the Operational Technology (OT) virtual network')
output otVnetId string = otVnet.id

@description('Resource ID of the Operational Technology (OT) devices subnet')
output otDevicesSubnetId string = otDevicesSubnet.id

@description('Resource ID of the Information Technology (IT) virtual network')
output itVnetId string = itVnet.id

@description('Resource ID of the Information Technology (IT) apron subnet')
output itApronSubnetId string = itApronSubnet.id

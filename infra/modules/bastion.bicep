targetScope = 'resourceGroup'

// General parameters

@description('Azure region for the Bastion host')
param location string

// Bastion parameters

@description('Name of the Bastion host')
param bastionName string

@description('Resource ID of the virtual network')
param vnetId string

// Bastion resources

resource bastion 'Microsoft.Network/bastionHosts@2025-09-01' = {
  name: bastionName
  location: location
  sku: {
    name: 'Developer'
  }
  properties: {
    virtualNetwork: {
      id: vnetId
    }
  }
}

// Outputs

@description('Resource ID of the Bastion host')
output bastionId string = bastion.id

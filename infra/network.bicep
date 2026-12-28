targetScope = 'resourceGroup'

// General parameters

@description('Azure region for infrastructure resources')
param location string = resourceGroup().location

// Bastion parameters

@description('Name of the IT network Bastion host')
param itBastionName string = 'vnet-it-bastion'

// Infrastructure modules

module network './modules/airport-network.bicep' = {
  name: 'network-deployment'
  params: {
    location: location
  }
}

// Bastion module

module bastion './modules/bastion.bicep' = {
  name: 'bastion-deployment'
  params: {
    location: location
    bastionName: itBastionName
    vnetId: network.outputs.itVnetId
  }
}

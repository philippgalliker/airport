targetScope = 'resourceGroup'

// General parameters

@description('Azure region for infrastructure resources')
param location string = resourceGroup().location

// Infrastructure modules

module network './modules/network.bicep' = {
  name: 'network-deployment'
  params: {
    location: location
  }
}

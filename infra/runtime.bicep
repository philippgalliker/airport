targetScope = 'resourceGroup'

// General parameters

@description('Azure region for runtime resources')
param location string = resourceGroup().location

// Network parameters

@description('Name of the resource group containing the network resources')
param networkResourceGroupName string

@description('Name of the IT virtual network')
param itVnetName string = 'vnet-it'

@description('Name of the apron subnet')
param itApronSubnetName string = 'snet-apron'

// Apron Gateway parameters

@description('Name of the Apron Gateway virtual machine')
param apronGatewayVmName string = 'vm-apron-gateway'

@description('Size of the Apron Gateway virtual machine')
param apronGatewayVmSize string = 'Standard_D2als_v6'

@description('Name of the Apron Gateway network interface')
param apronGatewayNicName string = 'nic-apron-gateway'

@description('Administrator username of the Apron Gateway')
param apronGatewayAdminUsername string

@description('Public SSH key for the Apron Gateway administrator')
param apronGatewayAdminPublicKey string

@description('Operating system image version of the Apron Gateway')
param apronGatewayImageVersion string

@description('Email address for automatic shutdown notifications')
param autoShutdownNotificationEmail string = ''

// Existing network resources

resource itVnet 'Microsoft.Network/virtualNetworks@2026-03-01' existing = {
  name: itVnetName
  scope: resourceGroup(networkResourceGroupName)
}

resource itApronSubnet 'Microsoft.Network/virtualNetworks/subnets@2026-03-01' existing = {
  parent: itVnet
  name: itApronSubnetName
}

// Runtime modules

module apronGateway './modules/linux-vm.bicep' = {
  name: 'apron-gateway-deployment'
  params: {
    location: location
    networkInterfaceName: apronGatewayNicName
    subnetId: itApronSubnet.id
    vmName: apronGatewayVmName
    vmSize: apronGatewayVmSize
    adminUsername: apronGatewayAdminUsername
    adminPublicKey: apronGatewayAdminPublicKey
    imageVersion: apronGatewayImageVersion
    autoShutdownEnabled: true
    autoShutdownNotificationEmail: autoShutdownNotificationEmail
  }
}

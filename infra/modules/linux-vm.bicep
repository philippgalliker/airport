targetScope = 'resourceGroup'

// General parameters

@description('Azure region for compute resources')
param location string

// Network interface parameters

@description('Name of the network interface')
param networkInterfaceName string

@description('Resource ID of the subnet for the network interface')
param subnetId string

@description('Enable accelerated networking on the network interface')
param enableAcceleratedNetworking bool = true

// Virtual machine parameters

@description('Name of the virtual machine')
param vmName string

@description('Size of the virtual machine')
param vmSize string

@description('Username of the local administrator account')
param adminUsername string

@description('Public SSH key for administrator authentication')
param adminPublicKey string

// OS disk parameters

@description('Storage account type of the OS disk')
@allowed([
  'Standard_LRS'
  'StandardSSD_LRS'
  'Premium_LRS'
])
param osDiskType string = 'StandardSSD_LRS'

// Operating system image parameters

@description('Publisher of the operating system image')
param imagePublisher string = 'canonical'

@description('Offer of the operating system image')
param imageOffer string = 'ubuntu-24_04-lts'

@description('SKU of the operating system image')
param imageSku string = 'server'

@description('Version of the operating system image')
param imageVersion string

// Auto-shutdown parameters

@description('Enable automatic daily shutdown of the virtual machine')
param autoShutdownEnabled bool

@description('Daily shutdown time in HHmm format')
param autoShutdownTime string = '2200'

@description('Time zone used for the automatic shutdown schedule')
param autoShutdownTimeZone string = 'W. Europe Standard Time'

@description('Email address for shutdown notifications')
param autoShutdownNotificationEmail string = ''

// Network interface resources

resource nic 'Microsoft.Network/networkInterfaces@2026-03-01' = {
  name: networkInterfaceName
  location: location
  properties: {
    enableAcceleratedNetworking: enableAcceleratedNetworking
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          primary: true
          subnet: {
            id: subnetId
          }
        }
      }
    ]
  }
}

// Virtual machine resources

resource vm 'Microsoft.Compute/virtualMachines@2026-04-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    storageProfile: {
      imageReference: {
        publisher: imagePublisher
        offer: imageOffer
        sku: imageSku
        version: imageVersion
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: osDiskType
        }
        deleteOption: 'Delete'
      }
      diskControllerType: 'NVMe'
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: adminPublicKey
            }
          ]
        }
        patchSettings: {
          assessmentMode: 'ImageDefault'
          patchMode: 'ImageDefault'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    additionalCapabilities: {
      hibernationEnabled: false
    }
  }
}

// Auto-shutdown resources

resource autoShutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = {
  name: 'shutdown-computevm-${vmName}'
  location: location
  properties: {
    status: autoShutdownEnabled ? 'Enabled' : 'Disabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: autoShutdownTime
    }
    timeZoneId: autoShutdownTimeZone
    targetResourceId: vm.id
    notificationSettings: {
      status: empty(autoShutdownNotificationEmail) ? 'Disabled' : 'Enabled'
      notificationLocale: 'en'
      timeInMinutes: 30
      emailRecipient: autoShutdownNotificationEmail
    }
  }
}

// Outputs

@description('Resource ID of the virtual machine')
output vmId string = vm.id

@description('Name of the virtual machine')
output vmName string = vm.name

@description('Resource ID of the network interface')
output nicId string = nic.id

@description('Private IPv4 address of the virtual machine')
output privateIpAddress string = nic.properties.ipConfigurations[0].properties.privateIPAddress

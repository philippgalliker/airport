using './runtime.bicep'

param networkResourceGroupName = 'rg-acdm-network-dev-sec'

param apronGatewayImageVersion = '24.04.202612220'

param apronGatewayAdminUsername = readEnvironmentVariable('AIRPORT_ADMIN_USERNAME')

param apronGatewayAdminPublicKey = readEnvironmentVariable('AIRPORT_SSH_PUBLIC_KEY')

param autoShutdownNotificationEmail = readEnvironmentVariable('AIRPORT_SHUTDOWN_EMAIL', '')

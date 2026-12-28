# Azure Infrastructure

## Prerequisites

- macOS with Azure CLI, Bicep and OpenSSH
- Azure subscription with required permissions

## Deployment

### 1. Azure login

```bash
az login
az account set --subscription "airportlab-acdm-dev"
```

### 2. Generate SSH key pair

Run once. Use a passphrase and do not overwrite existing keys.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh

ssh-keygen -t ed25519 -a 64 \
  -C "airport-apron-gateway-dev" \
  -f ~/.ssh/airport-apron-gateway-dev
```

### 3. Set environment variables

Run before each deployment session.

```bash
export AIRPORT_ADMIN_USERNAME='<admin-username>'
export AIRPORT_SSH_PUBLIC_KEY="$(cat ~/.ssh/airport-apron-gateway-dev.pub)"

export AIRPORT_SHUTDOWN_EMAIL='<email-address>'
```

### 4. Create resource groups

```bash
az group create \
  --name rg-acdm-network-dev-sec \
  --location swedencentral

az group create \
  --name rg-acdm-runtime-dev-sec \
  --location swedencentral
```

### 5. Deploy network infrastructure

Validate and review planned changes:

```bash
az deployment group validate \
  --resource-group rg-acdm-network-dev-sec \
  --template-file infra/network.bicep

az deployment group what-if \
  --resource-group rg-acdm-network-dev-sec \
  --template-file infra/network.bicep
```

Deploy after reviewing the changes:

```bash
az deployment group create \
  --resource-group rg-acdm-network-dev-sec \
  --template-file infra/network.bicep
```

### 6. Deploy runtime infrastructure

Validate and review planned changes:

```bash
az deployment group validate \
  --resource-group rg-acdm-runtime-dev-sec \
  --parameters infra/runtime.dev.bicepparam

az deployment group what-if \
  --resource-group rg-acdm-runtime-dev-sec \
  --parameters infra/runtime.dev.bicepparam
```

Deploy after reviewing the changes:

```bash
az deployment group create \
  --resource-group rg-acdm-runtime-dev-sec \
  --parameters infra/runtime.dev.bicepparam
```

### 7. Verify deployment

```bash
az resource list \
  --resource-group rg-acdm-network-dev-sec \
  --output table

az resource list \
  --resource-group rg-acdm-runtime-dev-sec \
  --output table
```

## Operations

### Connect to the Apron Gateway VM via Azure Bastion

1. In the Azure portal, open **Virtual machines** → **vm-apron-gateway**.
2. Select **Connect** → **Bastion**.
3. Under **Authentication Type**, select **SSH Private Key from Local File**.
4. Verify that **Username** matches the value of `AIRPORT_ADMIN_USERNAME`
   used during deployment.
5. Under **Local File**, select `~/.ssh/airport-apron-gateway-dev`
   (the private key without `.pub`).
   On macOS, press `Cmd+Shift+G` in the file picker to open `~/.ssh/`.
6. Enter the SSH key passphrase when prompted.
7. Select **Connect** to open the SSH session.

Run `hostname` and `whoami` to verify the VM name and signed-in user.
Run `exit` to close the SSH session.

### Check virtual machine power state

```bash
az vm get-instance-view \
  --resource-group rg-acdm-runtime-dev-sec \
  --name vm-apron-gateway \
  --query "instanceView.statuses[?starts_with(code, 'PowerState/')].displayStatus" \
  --output tsv
```

### Start virtual machine

```bash
az vm start \
  --resource-group rg-acdm-runtime-dev-sec \
  --name vm-apron-gateway
```

### Deallocate virtual machine

Deallocate unused virtual machines to avoid compute charges.
Storage charges continue to apply.

```bash
az vm deallocate \
  --resource-group rg-acdm-runtime-dev-sec \
  --name vm-apron-gateway
```

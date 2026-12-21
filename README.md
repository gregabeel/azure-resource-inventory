# Azure Resource Inventory

A beginner-friendly, **read-only** Azure PowerShell project. It lists resources in
the currently selected Azure subscription and exports the inventory to a CSV file.
It does not create, modify, or delete Azure resources.

## Prerequisites

- PowerShell 5.1 or later
- An Azure account with access to a subscription (the built-in **Reader** role is
  sufficient)
- The `Az.Accounts` and `Az.Resources` PowerShell modules

Install the modules for your user:

```powershell
Install-Module Az.Accounts, Az.Resources -Scope CurrentUser
```

## Run the inventory

Clone this repository, open PowerShell in the project directory, then sign in:

```powershell
Connect-AzAccount
```

If you can access multiple subscriptions, select the one to report on:

```powershell
Get-AzSubscription
Set-AzContext -SubscriptionId '<subscription-id>'
```

Run the script from the project directory:

```powershell
./scripts/Get-AzureResourceInventory.ps1
```

The report is written to `azure-resource-inventory.csv` in the current directory.
To choose a different file:

```powershell
./scripts/Get-AzureResourceInventory.ps1 -OutputPath './reports/resources.csv'
```

The output directory must already exist. Running the script again replaces the
CSV at that path. An empty subscription still produces a CSV with column headers.

## CSV columns

`Name`, `ResourceType`, `ResourceGroupName`, `Location`, `SubscriptionName`,
`SubscriptionId`, and `ResourceId`.

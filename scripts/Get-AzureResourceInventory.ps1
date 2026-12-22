#Requires -Modules Az.Accounts, Az.Resources

<#
.SYNOPSIS
    Exports Azure resources from the selected subscription to a CSV file.

.DESCRIPTION
    Uses the current Azure PowerShell context, adds subscription details to each
    resource, and writes a read-only inventory report to the requested location.
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    # Destination CSV path. Relative paths are resolved from the current directory.
    [string]$OutputPath = './azure-resource-inventory.csv'
)

# Stop immediately when a command or operation fails.
$ErrorActionPreference = 'Stop'

# Use the existing Azure session, or start an interactive sign-in if needed.
$context = Get-AzContext
if (-not $context) {
    Connect-AzAccount | Out-Null
    $context = Get-AzContext
}

# Reporting requires a valid selected subscription; abort with a clear error if none is available.
if (-not $context -or -not $context.Subscription -or -not $context.Subscription.Id) {
    throw 'No Azure subscription is selected. Sign in and select a subscription with Set-AzContext.'
}

# Convert the requested path to an absolute path and verify that its parent directory exists.
$fullOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$outputDirectory = [System.IO.Path]::GetDirectoryName($fullOutputPath)
if (-not (Test-Path -LiteralPath $outputDirectory -PathType Container)) {
    throw "Output directory does not exist: $outputDirectory"
}

# Query all accessible resources and shape the properties that will appear in the CSV.
$resources = @(
    Get-AzResource | Select-Object `
        Name,
        ResourceType,
        ResourceGroupName,
        Location,
        @{ Name = 'SubscriptionName'; Expression = { $context.Subscription.Name } },
        @{ Name = 'SubscriptionId'; Expression = { $context.Subscription.Id } },
        ResourceId
)

if ($resources.Count -gt 0) {
    # Export the collected resource objects as CSV, without PowerShell type metadata.
    $resources | Export-Csv -LiteralPath $fullOutputPath -NoTypeInformation -Encoding utf8
}
else {
    # Preserve the CSV format by writing only the header when the subscription has no resources.
    'Name,ResourceType,ResourceGroupName,Location,SubscriptionName,SubscriptionId,ResourceId' |
        Set-Content -LiteralPath $fullOutputPath -Encoding utf8
}

# Confirm the export count, selected subscription, and destination to the caller.
Write-Host "Exported $($resources.Count) resources from '$($context.Subscription.Name)' to '$fullOutputPath'."

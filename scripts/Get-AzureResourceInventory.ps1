#Requires -Modules Az.Accounts, Az.Resources

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$OutputPath = './azure-resource-inventory.csv'
)

$ErrorActionPreference = 'Stop'

$context = Get-AzContext
if (-not $context) {
    Connect-AzAccount | Out-Null
    $context = Get-AzContext
}

if (-not $context -or -not $context.Subscription -or -not $context.Subscription.Id) {
    throw 'No Azure subscription is selected. Sign in and select a subscription with Set-AzContext.'
}

$fullOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$outputDirectory = [System.IO.Path]::GetDirectoryName($fullOutputPath)
if (-not (Test-Path -LiteralPath $outputDirectory -PathType Container)) {
    throw "Output directory does not exist: $outputDirectory"
}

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
    $resources | Export-Csv -LiteralPath $fullOutputPath -NoTypeInformation -Encoding utf8
}
else {
    'Name,ResourceType,ResourceGroupName,Location,SubscriptionName,SubscriptionId,ResourceId' |
        Set-Content -LiteralPath $fullOutputPath -Encoding utf8
}

Write-Host "Exported $($resources.Count) resources from '$($context.Subscription.Name)' to '$fullOutputPath'."

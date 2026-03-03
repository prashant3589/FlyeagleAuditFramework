# Create FlyEagle Audit Service Principal with Required Roles

param(
    [string]$AppName = "FlyEagle-Audit-SP"
)

Write-Host "Creating Service Principal..." -ForegroundColor Cyan

# Create Service Principal
$sp = New-AzADServicePrincipal -DisplayName $AppName

Start-Sleep -Seconds 10  # Allow propagation

# Get current subscription
$subscription = Get-AzContext

$roles = @(
    "Reader",
    "Security Reader",
    "Cost Management Reader",
    "Monitoring Reader"
)

foreach ($role in $roles) {

    Write-Host "Assigning role: $role" -ForegroundColor Yellow

    New-AzRoleAssignment `
        -ObjectId $sp.Id `
        -RoleDefinitionName $role `
        -Scope "/subscriptions/$($subscription.Subscription.Id)"
}

Write-Host "`nService Principal Created Successfully!" -ForegroundColor Green
Write-Host "----------------------------------------"
Write-Host "ClientId: $($sp.AppId)"
Write-Host "TenantId: $($subscription.Tenant.Id)"
Write-Host "ObjectId: $($sp.Id)"
Write-Host "----------------------------------------"
Write-Host "IMPORTANT: Generate secret using:"
Write-Host "New-AzADAppCredential -ApplicationId $($sp.AppId)"
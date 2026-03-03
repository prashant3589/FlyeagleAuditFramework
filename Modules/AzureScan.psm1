
function Invoke-AzureSecurityScan {
    $results = @()
    $owners = Get-AzRoleAssignment | Where-Object {$_.RoleDefinitionName -eq "Owner"}
    foreach ($o in $owners) {
        $results += [PSCustomObject]@{
            Resource = $o.Scope
            Issue = "Excessive Owner Role"
            Risk = "High"
            EstimatedImpactUSD = 50000
            Recommendation = "Implement PIM and reduce permanent Owner roles"
        }
    }
    return $results
}

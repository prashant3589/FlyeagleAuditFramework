
function Invoke-Remediation {
    param($Findings)
    foreach ($f in $Findings) {
        Write-Host "Reviewing fix for $($f.Resource)"
    }
}

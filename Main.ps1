
param(
    [switch]$EnableFix,
    [ValidateSet("Audit","AuditAndFix")]
    [string]$Mode = "Audit",
    [string]$Org,
    [string]$Project,
    [string]$PAT,
    [string]$RepoPath = ".\Repos",
    [string]$OutputPath = ".\Output"
)

Import-Module .\Modules\AzureScan.psm1
Import-Module .\Modules\DevOpsScan.psm1
Import-Module .\Modules\RepoScan.psm1
Import-Module .\Modules\Scoring.psm1
Import-Module .\Modules\Reporting.psm1
Import-Module .\Modules\Remediation.psm1

Connect-AzAccount

$azureResults = Invoke-AzureSecurityScan
$devopsResults = Invoke-DevOpsScan -Org $Org -Project $Project -PAT $PAT
$repoResults   = Invoke-RepoScan -RepoPath $RepoPath

$allResults = $azureResults + $devopsResults + $repoResults

$score = Calculate-RiskScore -Findings $allResults

if ($Mode -eq "AuditAndFix" -and $EnableFix) {
    Invoke-Remediation -Findings $allResults
}

Generate-AuditReport -Findings $allResults -RiskScore $score -OutputPath $OutputPath

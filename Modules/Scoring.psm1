
function Calculate-RiskScore {
    param($Findings)
    $totalImpact = ($Findings | Measure-Object EstimatedImpactUSD -Sum).Sum
    $riskCount = $Findings.Count
    return [PSCustomObject]@{
        TotalFindings = $riskCount
        TotalEstimatedExposureUSD = $totalImpact
        MaturityScore = if ($riskCount -gt 20) {2} elseif ($riskCount -gt 10) {3} else {4}
    }
}

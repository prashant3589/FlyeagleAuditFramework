# AzureScan.psm1
# FlyEagle Enterprise Azure Infra + Cost + Idle Scanner + Report Engine

function Invoke-AzureSecurityScan {

    param(
        [switch]$GenerateReport,
        [ValidateSet("HTML","CSV","JSON")]
        [string]$ReportFormat = "HTML",
        [string]$ReportPath = ".\Output\AzureAuditReport"
    )

    Write-Host "🔍 Starting Azure Enterprise Scan..." -ForegroundColor Cyan

    $results = @()
    $totalSavings = 0

    $subs = Get-AzSubscription

    foreach ($sub in $subs) {

        Set-AzContext -SubscriptionId $sub.Id | Out-Null

        Write-Host "Scanning Subscription: $($sub.Name)" -ForegroundColor Yellow

        $resources = Get-AzResource

        foreach ($res in $resources) {

            $cost = Get-ResourceMonthlyCost -SubscriptionId $sub.Id -ResourceId $res.ResourceId
            $idle = Test-ResourceIdle -Resource $res
            $recommendation = Get-Recommendation -Resource $res -IsIdle $idle

            $estimatedSavings = if ($idle) { $cost } else { 0 }
            $totalSavings += $estimatedSavings

            $results += [PSCustomObject]@{
                Subscription     = $sub.Name
                ResourceName     = $res.Name
                ResourceType     = $res.ResourceType
                Location         = $res.Location
                MonthlyCostUSD   = $cost
                Idle30Days       = $idle
                EstimatedSavings = $estimatedSavings
                Recommendation   = $recommendation
            }
        }
    }

    Write-Host "Total Potential Savings: $$totalSavings" -ForegroundColor Green

    if ($GenerateReport) {
        Generate-AzureReport -Results $results -TotalSavings $totalSavings -Format $ReportFormat -Path $ReportPath
    }

    return $results
}

# -------------------------------------------------
# REPORT GENERATOR
# -------------------------------------------------

function Generate-AzureReport {

    param(
        $Results,
        $TotalSavings,
        $Format,
        $Path
    )

    if (!(Test-Path (Split-Path $Path))) {
        New-Item -ItemType Directory -Path (Split-Path $Path) | Out-Null
    }

    switch ($Format) {

        "CSV" {
            $Results | Export-Csv "$Path.csv" -NoTypeInformation
            Write-Host "CSV Report Generated: $Path.csv"
        }

        "JSON" {
            $Results | ConvertTo-Json -Depth 5 | Out-File "$Path.json"
            Write-Host "JSON Report Generated: $Path.json"
        }

        "HTML" {

            $html = @"
<html>
<head>
<style>
body { font-family: Segoe UI; }
h1 { color:#0B3C5D; }
table { border-collapse: collapse; width:100%; }
th, td { border:1px solid #ddd; padding:8px; }
th { background:#0B3C5D; color:white; }
tr:nth-child(even) { background:#f2f2f2; }
</style>
</head>
<body>
<h1>FlyEagle Azure Cost & Security Audit Report</h1>
<h3>Total Potential Savings (30 Days): $$TotalSavings</h3>
<table>
<tr>
<th>Subscription</th>
<th>Resource</th>
<th>Type</th>
<th>Cost (USD)</th>
<th>Idle 30 Days</th>
<th>Est. Savings</th>
<th>Recommendation</th>
</tr>
"@

            foreach ($r in $Results) {
                $html += "<tr>
<td>$($r.Subscription)</td>
<td>$($r.ResourceName)</td>
<td>$($r.ResourceType)</td>
<td>$($r.MonthlyCostUSD)</td>
<td>$($r.Idle30Days)</td>
<td>$($r.EstimatedSavings)</td>
<td>$($r.Recommendation)</td>
</tr>"
            }

            $html += "</table></body></html>"

            $html | Out-File "$Path.html" -Encoding utf8
            Write-Host "HTML Report Generated: $Path.html"
        }
    }
}
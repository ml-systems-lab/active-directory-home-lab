#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory,DhcpServer,GroupPolicy
# Run ONLY on the isolated DC01 lab after deploying; exports real output for review.
param([string]$OutputDirectory = (Join-Path $PSScriptRoot '../evidence/runtime'))
$ErrorActionPreference = 'Stop'
$domain = Get-ADDomain
if ($env:COMPUTERNAME -ne 'DC01' -or $domain.DNSRoot -ne 'corp.example.test') { throw 'Wrong environment.' }
$root = "OU=Lab,$($domain.DistinguishedName)"
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
Get-ADUser -Filter * -SearchBase $root -Properties Department | Select-Object SamAccountName,Department,Enabled | Export-Csv (Join-Path $OutputDirectory 'lab-users.csv') -NoTypeInformation
Get-ADComputer -Filter * -SearchBase "OU=Workstations,$root" | Select-Object Name,Enabled | Export-Csv (Join-Path $OutputDirectory 'workstations.csv') -NoTypeInformation
Get-ADGroup -Filter * -SearchBase $root | ForEach-Object {
    [pscustomobject]@{ Name=$_.Name; Members=(@(Get-ADGroupMember $_).SamAccountName -join ', ') }
} | Export-Csv (Join-Path $OutputDirectory 'department-groups.csv') -NoTypeInformation
Get-DhcpServerv4Scope -ScopeId 10.77.10.0 | Select-Object ScopeId,StartRange,EndRange,SubnetMask,State | Export-Csv (Join-Path $OutputDirectory 'dhcp-scope.csv') -NoTypeInformation
Get-DhcpServerv4Lease -ScopeId 10.77.10.0 | Select-Object IPAddress,HostName,AddressState | Export-Csv (Join-Path $OutputDirectory 'dhcp-leases.csv') -NoTypeInformation
Get-SmbShare | Where-Object Name -in @('IT','HR','Finance','Management') | ForEach-Object { Get-SmbShareAccess -Name $_.Name } | Select-Object Name,AccountName,AccessControlType,AccessRight | Export-Csv (Join-Path $OutputDirectory 'share-permissions.csv') -NoTypeInformation
Get-GPOReport -Name 'Lab Workstation Lock' -ReportType Html -Path (Join-Path $OutputDirectory 'workstation-gpo.html')
Write-Host "Actual server evidence saved to $OutputDirectory. Inspect and sanitize before publishing. Perform client-side tests separately."

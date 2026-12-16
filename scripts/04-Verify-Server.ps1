#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory,DhcpServer,GroupPolicy
$ErrorActionPreference = 'Stop'
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'corp.example.test') { throw 'Wrong domain.' }
$root = "OU=Lab,$($domain.DistinguishedName)"
function Check($Name, [bool]$Pass, $Detail) {
    [pscustomobject]@{ Test=$Name; Result=if($Pass){'PASS'}else{'FAIL'}; Detail=$Detail }
}
$users = @(Get-ADUser -Filter * -SearchBase $root)
$clients = @(Get-ADComputer -Filter * -SearchBase "OU=Workstations,$root")
$groupList = @(Get-ADGroup -Filter 'Name -like "GG-*"' -SearchBase $root)
$scope = Get-DhcpServerv4Scope -ScopeId 10.77.10.0
$shares = @(Get-SmbShare | Where-Object Name -in @('IT','HR','Finance','Management'))
$links = @((Get-GPInheritance -Target "OU=Workstations,$root").GpoLinks | Where-Object DisplayName -eq 'Lab Workstation Lock')
$clientsFound = @($clients | Where-Object Name -in @('CLIENT01','CLIENT02'))
$dns = Resolve-DnsName '_ldap._tcp.dc._msdcs.corp.example.test' -Type SRV -Server 10.77.10.10
$out = @(
    Check 'Synthetic accounts' ($users.Count -eq 20 -and @($users | Where-Object Enabled).Count -eq 20) "$($users.Count) found"
    Check 'Department groups' ($groupList.Count -eq 4) "$($groupList.Count) found"
    foreach($group in $groupList) { Check "$($group.Name) members" (@(Get-ADGroupMember $group).Count -eq 5) "$(@(Get-ADGroupMember $group).Count) found" }
    Check 'Joined workstations' ($clientsFound.Count -eq 2) ($clientsFound.Name -join ', ')
    Check 'DHCP scope' ($scope.State -eq 'Active') "$($scope.StartRange) - $($scope.EndRange)"
    Check 'Department shares' ($shares.Count -eq 4) ($shares.Name -join ', ')
    Check 'Workstation GPO link' ($links.Count -eq 1 -and $links[0].Enabled -eq $true) 'Lab Workstation Lock'
    Check 'AD DNS service record' (@($dns | Where-Object Type -eq 'SRV').Count -gt 0) 'LDAP SRV lookup'
)
$out | Format-Table -AutoSize
Write-Host 'Server-side checks do not prove client sign-in, effective access or GPO application. Perform the manual checklist.'
if ($out.Result -contains 'FAIL') { exit 1 }

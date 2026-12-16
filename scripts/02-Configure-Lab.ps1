#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory
# Fresh lab only. Run on DC01 after domain promotion and reboot.
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
$domain = Get-ADDomain
if ($env:COMPUTERNAME -ne 'DC01' -or $domain.DNSRoot -ne 'corp.example.test') { throw 'This script is for the isolated CORP lab only.' }
if ((Get-NetAdapter | Where-Object Status -eq 'Up' | Measure-Object).Count -ne 1 -or (Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)) { throw 'Disconnect all non-lab NICs and remove default gateway.' }
if ((Read-Host 'Type ISOLATED to confirm DHCP will reach only your lab VMs') -ne 'ISOLATED') { throw 'Cancelled.' }
$base = $domain.DistinguishedName
$root = "OU=Lab,$base"
$departments = @('IT','HR','Finance','Management')
$users = Import-Csv (Join-Path $PSScriptRoot '../data/employees.csv')
if ($users.Count -ne 20) { throw 'Expected 20 synthetic employees.' }
$password = Read-Host 'Temporary password for fictional lab users only (12+ chars, complex; never reuse a real password)' -AsSecureString
function Ensure-OU([string]$Name,[string]$Parent) {
    if (!(Get-ADOrganizationalUnit -LDAPFilter "(ou=$Name)" -SearchBase $Parent -SearchScope OneLevel)) {
        New-ADOrganizationalUnit -Name $Name -Path $Parent -ProtectedFromAccidentalDeletion $true
    }
}
Ensure-OU 'Lab' $base
Ensure-OU 'Workstations' $root
Set-ADDefaultDomainPasswordPolicy -Identity $domain.DNSRoot -MinPasswordLength 12 -ComplexityEnabled $true -LockoutThreshold 5 -LockoutDuration (New-TimeSpan -Minutes 15) -LockoutObservationWindow (New-TimeSpan -Minutes 15)
foreach ($dept in $departments) {
    Ensure-OU $dept $root
    $path = "OU=$dept,$root"
    $group = "GG-$dept"
    if (!(Get-ADGroup -Filter "SamAccountName -eq '$group'")) {
        New-ADGroup -Name $group -SamAccountName $group -GroupScope Global -GroupCategory Security -Path $path
    }
    foreach ($user in ($users | Where-Object Department -eq $dept)) {
        $sam = $user.Username
        if (!(Get-ADUser -Filter "SamAccountName -eq '$sam'")) {
            New-ADUser -Name $user.DisplayName -SamAccountName $sam -UserPrincipalName "$sam@$($domain.DNSRoot)" -Department $dept -Path $path -AccountPassword $password -Enabled $true -ChangePasswordAtLogon $true
        }
        Add-ADGroupMember -Identity $group -Members $sam
    }
    # Dedicated department folders; SYSTEM, built-in Administrators, and the department group.
    $folder = "C:\LabShares\$dept"
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $groupSid = (Get-ADGroup $group).SID.Value
    & icacls.exe $folder /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' "*${groupSid}:(OI)(CI)M" | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "ACL configuration failed: $folder" }
    $admin = ([System.Security.Principal.SecurityIdentifier]'S-1-5-32-544').Translate([System.Security.Principal.NTAccount]).Value
    if (!(Get-SmbShare -Name $dept -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $dept -Path $folder -FullAccess $admin -ChangeAccess "CORP\$group" | Out-Host
    }
}
# A machine inactivity lock GPO scoped only to lab workstations.
Install-WindowsFeature GPMC | Out-Host
Import-Module GroupPolicy
$gpoName = 'Lab Workstation Lock'
$target = "OU=Workstations,$root"
$gpo = Get-GPO -Name $gpoName -ErrorAction SilentlyContinue
if (!$gpo) { $gpo = New-GPO -Name $gpoName }
Set-GPRegistryValue -Name $gpoName -Key 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System' -ValueName 'InactivityTimeoutSecs' -Type DWord -Value 300 | Out-Null
if (!( (Get-GPInheritance -Target $target).GpoLinks | Where-Object DisplayName -eq $gpoName )) {
    New-GPLink -Name $gpoName -Target $target | Out-Null
}
# DHCP: no default gateway is advertised; the isolated clients use DC01 for DNS.
Install-WindowsFeature DHCP -IncludeManagementTools | Out-Host
Import-Module DhcpServer
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer
if (!(Get-DhcpServerInDC | Where-Object DnsName -eq 'dc01.corp.example.test')) {
    Add-DhcpServerInDC -DnsName 'dc01.corp.example.test' -IPAddress 10.77.10.10
}
if (!(Get-DhcpServerv4Scope -ScopeId 10.77.10.0 -ErrorAction SilentlyContinue)) {
    Add-DhcpServerv4Scope -Name 'CORP isolated clients' -StartRange 10.77.10.100 -EndRange 10.77.10.199 -SubnetMask 255.255.255.0 -State Active
}
Set-DhcpServerv4OptionValue -ScopeId 10.77.10.0 -DnsServer 10.77.10.10 -DnsDomain 'corp.example.test'
Write-Host 'Provisioning finished. Run 04-Verify-Server.ps1 and validate on clients.'

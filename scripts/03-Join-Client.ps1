#Requires -RunAsAdministrator
# Run inside each isolated Windows 11 Pro/Enterprise guest, never the host PC.
param([Parameter(Mandatory)][ValidateSet('CLIENT01','CLIENT02')][string]$Name)
$ErrorActionPreference = 'Stop'
if ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) { throw 'Already domain joined.' }
if ((Get-NetAdapter | Where-Object Status -eq 'Up' | Measure-Object).Count -ne 1 -or (Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)) { throw 'Expected isolated lab adapter with no gateway. Check DHCP.' }
if (!(Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like '10.77.10.*')) { throw 'Client must have a lab IPv4 address.' }
if ((Read-Host 'Type LABVM to confirm this is a disposable client VM') -ne 'LABVM') { throw 'Cancelled.' }
Resolve-DnsName -Name '_ldap._tcp.dc._msdcs.corp.example.test' -Type SRV -Server 10.77.10.10 | Out-Host
$cred = Get-Credential -UserName 'CORP\Administrator' -Message 'Lab domain admin credentials'
Add-Computer -DomainName 'corp.example.test' -NewName $Name -OUPath 'OU=Workstations,OU=Lab,DC=corp,DC=example,DC=test' -Credential $cred -Restart

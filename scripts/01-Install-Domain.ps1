# Run as Administrator in Windows PowerShell 5.1 on a fresh, isolated DC01 VM.
# This creates a new forest and restarts the VM. Never run on a real network.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'DC01') { throw 'Rename the lab server DC01 and reboot first.' }
if ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) { throw 'Already domain joined; stop.' }
$adapters = @(Get-NetAdapter | Where-Object Status -eq 'Up')
if ($adapters.Count -ne 1 -or !(Get-NetIPAddress -InterfaceIndex $adapters[0].ifIndex -AddressFamily IPv4 | Where-Object { $_.IPAddress -eq '10.77.10.10' -and $_.PrefixLength -eq 24 })) { throw 'Expected one isolated active NIC with 10.77.10.10/24. Follow setup guide.' }
if (Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue) { throw 'Remove the default gateway and disconnect NAT/bridged adapters first.' }
if ((Read-Host 'Type ISOLATED to confirm this is your disposable lab VM') -ne 'ISOLATED') { throw 'Cancelled.' }
$dsrm = Read-Host 'Enter a unique Directory Services Restore Mode password' -AsSecureString
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools | Out-Host
Install-ADDSForest -DomainName 'corp.example.test' -DomainNetbiosName 'CORP' -InstallDns -SafeModeAdministratorPassword $dsrm -Force

# Verification record

Status: not yet run. Replace Pending with Pass/Fail and actual outcomes after testing; do not present expected results as observations.

| Test | How to verify | Expected | Actual | Evidence |
|---|---|---|---|---|
| AD forest | DC: Get-ADDomain | corp.example.test | Pending | |
| 20 users and 4 groups | DC: 04-Verify-Server.ps1 | All counts match | Pending | |
| DHCP clients | Clients: ipconfig /all; DC: Get-DhcpServerv4Lease -ScopeId 10.77.10.0 | 100–199, DNS .10, no gateway | Pending | |
| DNS service records | Client: nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.example.test | DC01 returned | Pending | |
| Domain join | Client: whoami; nltest /dsgetdc:corp.example.test | CORP identity and DC01 | Pending | |
| Effective GPO | Admin on client: gpupdate /force; gpresult /r /scope computer; check registry | Lab Workstation Lock applied; InactivityTimeoutSecs = 300 | Pending | |
| Department share allowed | Sign in as it01; create a harmless test file in \\DC01\IT | Write succeeds | Pending | |
| Cross-department denied | As it01, attempt \\DC01\HR | Access denied | Pending | |
| HR access | Sign in as hr01; create file in \\DC01\HR | Write succeeds | Pending | |
| Account lockout and recovery | Account lockout exercise in scenarios | Locked user successfully unlocked | Pending | |

Registry query: `reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v InactivityTimeoutSecs`. After user group changes, sign out/in to refresh the access token. Test new sessions; cached SMB credentials can invalidate a permissions test.

Date tested: [actual date]
Windows Server version: [actual version]
Windows 11 version(s): [actual versions]
Hypervisor: [actual]
Issues, fixes, limitations: [actual]

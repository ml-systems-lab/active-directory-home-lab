# Help desk practice tickets

These are planned exercises, not historical incidents. Use only fictional accounts on the isolated lab. Keep your lab administrator separate; never test lockout on the admin account. Take a snapshot first. Restore baseline after each exercise.

| ID | Incident / reproduce | Diagnose | Resolution / proof |
|---|---|---|---|
| HD-001 | User forgot their password; use hr02 | Confirm identity in simulated workflow, Get-ADUser hr02 | Set-ADAccountPassword hr02 -Reset -NewPassword (Read-Host -AsSecureString); Set-ADUser hr02 -ChangePasswordAtLogon $true; sign in |
| HD-002 | Repeat incorrect sign-in on hr03 until locked | Search-ADAccount -LockedOut; Get-ADUser hr03 -Properties LockedOut | Unlock-ADAccount hr03; verify correct sign-in |
| HD-003 | Client DNS points to an unused lab IP | ipconfig /all; nslookup; nltest | Restore automatic DNS; ipconfig /flushdns; verify SRV lookup |
| HD-004 | Disable client NIC | Get-NetAdapter; ipconfig | Enable NIC via console; ipconfig /renew; verify lease |
| HD-005 | User lacks department share access | whoami /groups; Get-ADGroupMember; Get-SmbShareAccess; Get-Acl | Confirm approved membership; assign correct group only if authorized; sign out/in; retest |
| HD-006 | Workstation GPO not updated | gpresult /r /scope computer; Get-ADComputer CLIENT01 -Properties DistinguishedName | Check OU and link; gpupdate /force; verify setting |
| HD-007 | User account disabled | Get-ADUser it04 -Properties Enabled | Enable-ADAccount it04 after simulated approval; verify sign-in |
| HD-008 | Incorrect workstation date/time (optional, modest change on client only) | w32tm /query /status; check clock and DNS | Correct time and w32tm /resync from elevated prompt; verify authentication |
| HD-009 | Client obtains wrong manual IP | ipconfig /all; compare subnet | Return adapter to DHCP; renew; verify correct pool |
| HD-010 | Name resolution works but share missing | Resolve-DnsName DC01; Test-NetConnection DC01 -Port 445; Get-SmbShare | Check actual share path and authorized permissions; retest using correct UNC |

## Ticket record (copy for each exercise)

- ID / date:
- Reported symptom / impact:
- Environment and affected account:
- Initial checks:
- Root cause (observed):
- Resolution (commands or UI):
- Post-fix test and actual result:
- Escalation or preventive measure:
- Screenshot path:

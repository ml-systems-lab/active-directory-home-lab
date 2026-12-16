# Deployment guide

## 1. Preparation (only virtual machines)

Use a hypervisor such as VirtualBox or VMware Workstation on your PC. Enable virtualization in firmware if needed. Suggested VMs: DC01 (2 vCPU, 4 GB RAM, 60 GB dynamic disk); client VMs (2 vCPU, 4–6 GB RAM, 64 GB dynamic disk each). Use Windows Server 2025 Standard Evaluation with Desktop Experience and Windows 11 Pro/Enterprise (not Home, which cannot join a traditional AD domain). Obtain ISOs from official Microsoft sources in the README; comply with licenses and Windows 11 virtual TPM/Secure Boot requirements. Evaluation versions need activation; install, activate and update VMs using NAT **before** configuring the domain/DHCP. Do not bypass licensing or Windows 11 requirements.

Copy this repository into each VM (e.g. via a temporary read-only shared folder). Keep a clean snapshot of each VM after OS installation. Never install server roles on your actual PC.

Shut down the VMs; set their only network adapter to an **internal** virtual switch called CORP-LAB. On VirtualBox choose Internal Network; in VMware use an isolated LAN segment. Disable any virtual DHCP on this segment, remove NAT/bridged/host adapters and disable any virtual routing to the Internet. All three VMs must use the same segment. No physical LAN connection. This is essential because a rogue DHCP server can disrupt real networks.

## 2. Promote DC01

In the server VM's elevated Windows PowerShell (not on your host):
 
```powershell
Rename-Computer -NewName DC01 -Restart
```

After reboot, open the adapter properties (ncpa.cpl), IPv4 Properties, and set IPv4 address 10.77.10.10, mask 255.255.255.0, **blank gateway**, preferred DNS 10.77.10.10, no alternate DNS. Verify with `ipconfig /all`. IPv6 may remain enabled. From the repo folder run:

```powershell
Unblock-File .\scripts\*.ps1
Set-ExecutionPolicy -Scope Process RemoteSigned
.\scripts\01-Install-Domain.ps1
```

Read the script before executing. It checks the adapter and prompts for a unique DSRM password. DNS delegation warnings are expected for this standalone private forest. Let the server restart. Log on as CORP\Administrator, using your server admin password. Verify AD DS and DNS in Server Manager and `Get-ADDomain`.

## 3. Provision domain objects and DHCP

Run the second script on DC01 in elevated Windows PowerShell:

```powershell
.\scripts\02-Configure-Lab.ps1
```

Use a unique temporary lab-only password for the synthetic accounts; the script prompts securely and requires users to change passwords on first sign-in. Do not commit this password. The script creates 20 users, groups, OUs, shares, GPO, password policy and the DHCP scope. Check that the DHCP service is running, authorized in AD, and bound only to the lab interface (DHCP console > server properties > Advanced > Bindings). If a command fails, read the error and correct the cause; do not blindly rerun on a nonfresh environment. This script is designed for a fresh lab and does not reconcile arbitrary existing ACLs or objects.

## 4. Join Windows 11 clients

Boot each VM. Ensure its only adapter uses DHCP (automatic IP and DNS), then in elevated PowerShell run `ipconfig /renew` and `ipconfig /all`. Expect an address within 10.77.10.100–199 and DNS 10.77.10.10. No default gateway.

Copy the repo locally; from the folder run:

```powershell
Unblock-File .\scripts\*.ps1
Set-ExecutionPolicy -Scope Process RemoteSigned
.\scripts\03-Join-Client.ps1 -Name CLIENT01
```

Use CLIENT02 on the second VM. The script joins the workstation OU and restarts. Sign in as CORP\it01 or CORP\hr01 (change the temporary password when prompted); use unique new lab-only passwords. If sign-in is initially unclear, select Other user. No fictional user is a local or domain administrator by default.

## 5. Verify, practice and document

On DC01 run ` .\scripts\04-Verify-Server.ps1 ` and record output. Verify user sign-in, leases, group policy and permissions on the clients using verification.md; the server check alone is not sufficient. Capture actual screenshots without passwords, personal details or real infrastructure. Practice at least three help desk scenarios and record your own root causes and resolutions.

If only one client is available, complete the one-client tests and state this limitation. Record the actual workstation count and observed test outcomes. When done, shut down the isolated lab or keep it segmented. Do not reconnect a DC running DHCP to a physical network.

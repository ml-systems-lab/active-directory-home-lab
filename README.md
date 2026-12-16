# Active Directory & Windows Server Home Lab

A reproducible, isolated Windows enterprise IT support lab for practicing domain administration, identity management, workstation onboarding, DNS/DHCP and least-privilege file access.

**Implementation status:** Configuration and build instructions prepared; actual VM deployment and client-side verification are pending. Update this statement only after completing the tests and recording evidence.

![Planned lab architecture](docs/architecture.png)

## Environment design

| System | Role | IPv4 | Suggested RAM |
|---|---|---|---:|
| DC01 | Windows Server 2025, AD DS, DNS, DHCP, SMB | 10.77.10.10/24 | 4 GB |
| CLIENT01 | Windows 11 Pro/Enterprise domain client | DHCP | 4 GB |
| CLIENT02 | Windows 11 Pro/Enterprise domain client | DHCP | 4 GB |

- Forest/domain: `corp.example.test`; NetBIOS: `CORP`.
- Internal virtual network: `CORP-LAB`; DHCP pool: 10.77.10.100–199.
- Four departments, each with five fictional users and a security group (20 total).
- Department-specific SMB/NTFS permissions, machine inactivity lock GPO, domain password and lockout policy.
- No default gateway or Internet access during lab operation; DHCP is isolated from physical networks.
- DC and file server roles are combined strictly for a small lab, not a recommended production design.

## Build and verification

1. Follow [setup instructions](docs/setup.md).
2. Use [help desk scenarios](docs/help-desk-scenarios.md) for practice.
3. Complete the [verification record](docs/verification.md) with actual observed results.
4. Store sanitized screenshots in [evidence](evidence/README.md).

## Repository map

- `scripts/` — PowerShell setup and verification.
- `data/employees.csv` — fictional user dataset.
- `docs/` — build, architecture and troubleshooting.
- `evidence/` — capture your own evidence; none has been fabricated.

## References

- [Microsoft: Deploy AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)
- [Microsoft: DHCP server quickstart](https://learn.microsoft.com/en-us/windows-server/networking/technologies/dhcp/quickstart-install-configure-dhcp-server)
- [Microsoft: Set-GPRegistryValue](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/set-gpregistryvalue)
- [Microsoft: Windows Server evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2025)
- [Microsoft: Windows 11 Enterprise evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise)

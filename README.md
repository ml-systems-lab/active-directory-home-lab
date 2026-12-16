# Active Directory & Windows Server Home Lab

An isolated enterprise IT lab designed around centralized identity, workstation onboarding, network services and least-privilege access. The environment represents a small organization with four departments and is implemented through PowerShell provisioning scripts, a synthetic identity dataset and a documented verification plan.

**Status:** Configuration package and offline design checks complete. Windows VM deployment and end-to-end verification pending.

![Lab architecture](docs/architecture.png)

## Technical scope

| Component | Design |
|---|---|
| Domain | corp.example.test (CORP) |
| Server | DC01, Windows Server, AD DS / DNS / DHCP / SMB |
| Endpoints | Two Windows 11 Pro or Enterprise clients |
| Identities | 20 synthetic users, five per department |
| Access management | Four security groups, departmental SMB shares and NTFS permissions |
| Group Policy | Workstation inactivity lock; domain password and lockout policy |
| Networking | Isolated 10.77.10.0/24 virtual network; DHCP .100–.199 |

## Implementation design

- **Identity and access:** Organizational units separate IT, HR, Finance and Management. Each department has its own global security group, with share and NTFS permissions scoped to its members.
- **Workstation management:** A dedicated OU holds domain-joined clients. A workstation GPO specifies a five-minute inactivity lock. Password and lockout settings are enforced at the domain level.
- **Network services:** The domain controller also provides AD-integrated DNS and a DHCP scope. The virtual network has no default gateway; it is not bridged to the physical network.
- **Automation:** Modular PowerShell scripts cover forest installation, domain provisioning, client joining, server verification and evidence export. Secrets are entered interactively rather than stored in the repository.
- **Support operations:** Ten simulated help desk scenarios cover account recovery, incorrect DNS, access permissions and client connectivity. These are exercises awaiting execution, not historical support tickets.

Combining AD DS, DHCP and SMB on one machine reduces lab resources; a production deployment would separate roles, incorporate redundant domain controllers and have a managed backup strategy.

## Validation

Six executable offline design checks passed, covering the synthetic identity dataset, addressing plan, domain consistency, isolation preflight, password/access design, and presence of service configuration commands.

- [Offline test output](evidence/design-checks.txt)
- [Native deployment and client-side validation matrix](docs/verification.md)
- [Help desk scenario library](docs/help-desk-scenarios.md)

The offline checks inspect files and configuration intent; they do not execute PowerShell or demonstrate a live domain. Runtime results and screenshots will be added following deployment.

## Reproducing the environment

- [Lab setup and deployment](docs/setup.md)
- [Provisioning and validation PowerShell](scripts/)
- [Synthetic employee dataset](data/employees.csv)
- [Offline test suite](tests/check_design.py)

Offline checks require Python 3: `python tests/check_design.py`.

On the isolated DC01, `scripts/05-Collect-Evidence.ps1` produces actual server-side evidence after provisioning. Client login, permissions, DNS and GPO checks are documented separately.

## References

- [Microsoft Learn — Deploy AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)
- [Microsoft Learn — DHCP server configuration](https://learn.microsoft.com/en-us/windows-server/networking/technologies/dhcp/quickstart-install-configure-dhcp-server)
- [Microsoft Learn — Group Policy registry value configuration](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/set-gpregistryvalue)

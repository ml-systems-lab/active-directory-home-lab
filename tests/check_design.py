"""Static data/configuration checks. No AD server or PowerShell execution."""
from pathlib import Path
from ipaddress import IPv4Address, IPv4Network
import csv
from collections import Counter
import unittest

ROOT = Path(__file__).resolve().parents[1]
INSTALL = (ROOT / 'scripts/01-Install-Domain.ps1').read_text()
CONFIG = (ROOT / 'scripts/02-Configure-Lab.ps1').read_text()
JOIN = (ROOT / 'scripts/03-Join-Client.ps1').read_text()
VERIFY = (ROOT / 'scripts/04-Verify-Server.ps1').read_text()


class LabDesign(unittest.TestCase):
    def setUp(self):
        with (ROOT / 'data/employees.csv').open(newline='') as f:
            self.users = list(csv.DictReader(f))

    def test_synthetic_identities(self):
        self.assertEqual(len(self.users), 20)
        self.assertEqual(len({u['Username'] for u in self.users}), 20)
        self.assertEqual(Counter(u['Department'] for u in self.users),
                         {'IT': 5, 'HR': 5, 'Finance': 5, 'Management': 5})
        self.assertTrue(all(u['Username'].startswith(u['Department'].lower()) for u in self.users))

    def test_domain_names_and_client_scope(self):
        for script in INSTALL, CONFIG, JOIN, VERIFY:
            self.assertIn('corp.example.test', script)
        self.assertIn("OU=Workstations,OU=Lab,DC=corp,DC=example,DC=test", JOIN)
        self.assertIn('CLIENT01', JOIN)
        self.assertIn('CLIENT02', JOIN)

    def test_addressing_plan(self):
        network = IPv4Network('10.77.10.0/24')
        server, start, end = map(IPv4Address, ('10.77.10.10', '10.77.10.100', '10.77.10.199'))
        self.assertTrue(server in network and start in network and end in network)
        self.assertFalse(start <= server <= end)
        self.assertEqual(int(end)-int(start)+1, 100)
        self.assertIn('-StartRange 10.77.10.100 -EndRange 10.77.10.199', CONFIG)
        self.assertIn('-DnsServer 10.77.10.10', CONFIG)

    def test_isolation_preflight_present(self):
        for script in INSTALL, CONFIG, JOIN:
            self.assertIn('Get-NetAdapter', script)
            self.assertIn('0.0.0.0/0', script)
            self.assertIn('Read-Host', script)
        self.assertIn('ISOLATED', INSTALL)
        self.assertIn('ISOLATED', CONFIG)

    def test_password_and_permission_design_present(self):
        self.assertIn('-AsSecureString', INSTALL)
        self.assertIn('-AsSecureString', CONFIG)
        self.assertIn('-ChangePasswordAtLogon $true', CONFIG)
        self.assertIn("-MinPasswordLength 12", CONFIG)
        self.assertIn('-LockoutThreshold 5', CONFIG)
        self.assertIn('/inheritance:r', CONFIG)
        self.assertIn('-ChangeAccess "CORP\\$group"', CONFIG)

    def test_service_and_check_commands_present(self):
        for command in ('Install-ADDSForest', 'Install-WindowsFeature'):
            self.assertIn(command, INSTALL)
        for command in ('New-ADUser', 'New-ADGroup', 'Set-GPRegistryValue',
                        'New-SmbShare', 'Add-DhcpServerInDC', 'Add-DhcpServerv4Scope'):
            self.assertIn(command, CONFIG)
        self.assertIn('Add-Computer', JOIN)
        self.assertIn('Get-DhcpServerv4Scope', VERIFY)
        self.assertIn('Get-GPInheritance', VERIFY)


if __name__ == '__main__':
    unittest.main(verbosity=2)

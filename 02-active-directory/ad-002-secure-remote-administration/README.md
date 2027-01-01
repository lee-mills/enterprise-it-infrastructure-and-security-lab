# AD-002: Secure Remote Administration of Active Directory (OpenSSH)

## Executive Summary
This case study documents the hardening and automated compliance enforcement of OpenSSH Server on a Windows Server 2025 Domain Controller (`DC01.seclab.test`). To eliminate manual configuration drift and reduce administrative attack surface, all controls defined in enterprise standard **STD-001 (`KB0010003`)** were audited against the live environment and codified into an idempotent PowerShell Policy-as-Code enforcement script under **Change Request `CHG0030006`**.

---

## Governance & Change Control
* **Governing Standard:** `STD-001` (`KB0010003`) — *Secure Remote Administration of Windows Server (OpenSSH)*
* **Change Record:** [`CHG0030006-Change-Record.pdf`](./CHG0030006-Change-Record.pdf)
* **Target System:** `DC01.seclab.test` (`192.168.122.10`)
* **Authorized Management Host:** `192.168.122.1`

![CHG0030006 Closed Change Ticket Header](./screenshots/CHG0030006-Chng-Ticket-Header-Closed.png)

---

## Automated Enforcement (Policy-as-Code)
Rather than relying on manual, one-off server changes, `STD-001` is enforced using an idempotent PowerShell script: **[`Enforce-STD001-SSH.ps1`](./scripts/Enforce-STD001-SSH.ps1)**.

### Script Controls & Safety Mechanisms
1. **Pre-Flight Key Verification:** Confirms all referenced `authorized_keys` files exist on disk before modifying `sshd_config`, aborting safely to prevent administrative lockouts.
2. **Host Firewall Scoping:** Enforces `OpenSSH-Server-In-TCP` (TCP/22) on the `Domain` profile, restricted strictly to the management jump host (`192.168.122.1` -> `192.168.122.10`).
3. **Active Directory RBAC:** Verifies the `GG_SSH_Admins` security group and ensures only authorized accounts are members.
4. **Key-Only `sshd_config` & Automatic Rollback:** Enforces `PasswordAuthentication no`, `AuthenticationMethods publickey`, `AllowGroups seclab\gg_ssh_admins`, and explicit per-user `Match User` blocks. Creates a timestamped backup before any write, validates syntax with `sshd -t`, and automatically rolls back on failure.
5. **Host Key ACLs & Service State:** Locks down private host keys (`ssh_host_*_key`) to `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators` and ensures `sshd` is `Running` and set to `Automatic`.

### Idempotent Execution Output
Running `Enforce-STD001-SSH.ps1` against `DC01` confirms all four controls pass with zero drift and without triggering an unnecessary `sshd` service restart:

![STD-001 Policy-as-Code Enforcement Output](./screenshots/ad-002-01-std001-enforcement-complete.png)

---

## Read-Only Baseline Audit
Prior to closing `CHG0030006`, a three-part read-only audit was executed on `DC01` to independently verify the live system state.

### 1. Key Inventory & Active `sshd_config`
Confirmed `adm.manderson_authorized_keys` and `administrator_authorized_keys` exist in `C:\ProgramData\ssh\` and match the active `Match User` directives in `sshd_config`.

![SSH Directory and sshd_config Audit](./screenshots/ad-002-02-ssh-audit.png)

### 2. Service Status, Port 22 Listener & NTFS Key ACLs
Confirmed `sshd` is `Running` (`Automatic`), actively listening on TCP/22, and that both authorized keys files enforce strict NTFS permissions with no broad `Users` or `Everyone` access.

![Service, Port 22 Listener, and Key ACL Audit](./screenshots/ad-002-03-ssh-audit.png)

### 3. Firewall Scoping & Active Directory RBAC
Confirmed `OpenSSH-Server-In-TCP` is scoped to the `Domain` profile (`192.168.122.1` -> `192.168.122.10`) and that `GG_SSH_Admins` contains only authorized administrative accounts.

![Firewall Scoping and AD Group Membership Audit](./screenshots/ad-002-04-ssh-audit.png)

---

## Enterprise Scaling Note
In this single-Domain-Controller lab, `STD-001` is enforced via a standalone idempotent PowerShell script to validate the underlying mechanics of host firewalls, Active Directory RBAC, and OpenSSH hardening. In a production enterprise, this baseline would be deployed at scale through **Group Policy (GPO)**, **PowerShell DSC**, or **Ansible** to prevent configuration drift, while privileged administrative sessions would be brokered through a **Privileged Access Management (PAM)** platform (such as CyberArk or BeyondTrust) using Just-in-Time (JIT) access, short-lived certificates, and full session recording.

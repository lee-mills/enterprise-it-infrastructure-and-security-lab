# STD-001: Secure Remote Administration of Windows Server

* **Document ID:** STD-001
* **Category:** Security Standard / Infrastructure Hardening
* **Applies To:** Domain Controllers (`DC01`) and Windows Server Infrastructure (`seclab.test`)
* **Owner:** Identity and Access Management (IAM) / Infrastructure Operations

---

## 1. Purpose
Define the mandatory security controls for remote headless administration of Windows Server Domain Controllers using OpenSSH, ensuring least privilege, network segmentation, and key-based authentication.

## 2. Mandatory Controls

1. **Network Access Restriction (Host Firewall)**
   * Inbound SSH (`TCP/22`) must be restricted to the **Domain** firewall profile.
   * Remote IP scope must be limited strictly to authorized administrative jump hosts (e.g., `192.168.122.1`), never `Any`.

2. **Identity & Role-Based Access Control (RBAC)**
   * Routine remote administration must use dedicated administrative accounts (e.g., `adm.<user>`) rather than built-in accounts (`Administrator`).
   * SSH login eligibility must be controlled exclusively via an Active Directory Global Security Group (`GG_SSH_Admins`), enforced by `AllowGroups` in `sshd_config`.

3. **Key-Based Authentication Policy**
   * Password authentication must be disabled (`PasswordAuthentication no`).
   * Public key authentication is mandatory (`PubkeyAuthentication yes`, `AuthenticationMethods publickey`).
   * Global authorized keys must be disabled (`AuthorizedKeysFile none`) and explicitly scoped per user via `Match User` blocks under `C:/ProgramData/ssh/`.

4. **Host Key Protection & Service Integrity**
   * Private SSH host keys (`C:\ProgramData\ssh\ssh_host_*_key`) must be owned by `NT AUTHORITY\SYSTEM`.
   * NTFS ACLs must restrict Full Control strictly to `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators`.

5. **Least Privilege & Separation of Duties**
   * Granting SSH access (`GG_SSH_Admins`) must **not** implicitly grant Domain Admin or local service-control privileges.

## 3. Verification Requirements
Before closing any related Change Request (`CHG`), administrators must validate:
* `sshd -t` returns exit code `0` (syntax valid).
* `sshd -T -C` confirms effective policy for the target user and source IP.
* Non-elevated administrative accounts can authenticate via SSH and query AD, while privileged service operations (`sc.exe query sshd`) return `Access is denied`.
* Removing a user from `GG_SSH_Admins` immediately revokes SSH access, and restoring membership re-enables it.

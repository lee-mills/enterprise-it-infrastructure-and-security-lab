# STD-001: Secure Remote Administration of Windows Server

* **Document ID:** STD-001 (`KB0010003`)
* **Category:** Security Standard / Infrastructure Hardening
* **Applies To:** Domain Controllers (`DC01`) and Windows Server Infrastructure (`seclab.test`)
* **Owner:** Identity and Access Management (IAM) / Infrastructure Operations

---

## 1. Purpose
Define the mandatory security controls for remote headless administration of Windows Server Domain Controllers using OpenSSH, ensuring least privilege, network segmentation, key-based authentication, and repeatable Policy-as-Code enforcement.

## 2. Mandatory Controls

1. **Network Access Restriction (Host Firewall)**
   * Inbound SSH (`TCP/22`) must be restricted to the **Domain** firewall profile.
   * Remote IP scope must be limited strictly to authorized administrative jump hosts (e.g., `192.168.122.1`), never `Any`.

2. **Identity & Role-Based Access Control (RBAC)**
   * Routine remote administration must use dedicated administrative accounts (e.g., `adm.<user>`). Built-in accounts (`Administrator`) are permitted only for break-glass recovery or automated configuration management and must remain subject to the same key-only and group controls.
   * SSH login eligibility must be controlled exclusively via an Active Directory Global Security Group (`GG_SSH_Admins`), enforced by `AllowGroups` in `sshd_config`.

3. **Key-Based Authentication Policy**
   * Password authentication must be disabled (`PasswordAuthentication no`).
   * Public key authentication is mandatory (`PubkeyAuthentication yes`, `AuthenticationMethods publickey`).
   * Global authorized keys must be disabled (`AuthorizedKeysFile none`) and explicitly scoped per user via `Match User` blocks under `C:/ProgramData/ssh/`.

4. **Host Key Protection & Service Integrity**
   * Private SSH host keys (`C:\ProgramData\ssh\ssh_host_*_key`) must have NTFS inheritance disabled, with Full Control restricted strictly to `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators`.
   * Authorized keys files must restrict NTFS permissions to `NT AUTHORITY\SYSTEM`, `BUILTIN\Administrators`, and (where applicable) read-only access for the owning account.
   * The `sshd` service must be configured for `Automatic` startup and verified as `Running`.

5. **Least Privilege & Separation of Duties**
   * Granting SSH access (`GG_SSH_Admins`) must **not** implicitly grant Domain Admin or local service-control privileges.

## 3. Verification Requirements
Before closing any related Change Request (`CHG`), administrators must validate:
* **Syntax & Rollback Safety:** `sshd -t` returns exit code `0` (syntax valid) prior to any service reload.
* **Key Inventory & Policy:** Active `sshd_config` directives and per-user `Match User` blocks align with existing authorized keys files in `C:\ProgramData\ssh\`.
* **Service, Listener & ACLs:** `sshd` is `Running` (`Automatic`), actively listening on `TCP/22`, and key file NTFS ACLs exclude broad `Users` or `Everyone` access.
* **Firewall & RBAC Scope:** `OpenSSH-Server-In-TCP` is scoped to the `Domain` profile and authorized jump host IP, and `GG_SSH_Admins` contains only approved accounts.
* **Idempotent Compliance:** Automated Policy-as-Code enforcement (`Enforce-STD001-SSH.ps1`) completes with all controls passing and zero configuration drift.

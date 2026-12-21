# Enterprise IT Infrastructure and Security Lab

A hands-on enterprise IT lab focused on Identity and Access Management (IAM), Active Directory administration, security operations, and IT service delivery.

The lab uses a simulated corporate environment to demonstrate operational procedures, technical troubleshooting, automation, and security controls through documented case studies.

## Featured Case Study

### [AD-001 — Enterprise Active Directory Domain Rename and Identity Continuity](./02%20-%20Active%20Directory/AD-001%20-%20Enterprise%20Active%20Directory%20Domain%20Rename%20and%20Identity%20Continuity/)

Executed an Active Directory forest and domain rename during a simulated corporate rebranding while preserving existing identities and group memberships.

| Validation | Outcome |
|---|---|
| User identities | 10 of 10 preserved |
| Security groups | 6 preserved |
| User Principal Names | 10 of 10 migrated |
| Security identifiers | Preserved |
| Group memberships | Verified |
| Workstation trust | Verified |
| Domain authentication | Verified |
| Active Directory and DNS diagnostics | Passed |

**Technologies:** Windows Server 2025, Windows 11 Enterprise, Active Directory Domain Services, DNS, Group Policy, PowerShell.

## Lab Architecture

[![Enterprise IT Infrastructure and Security Lab Architecture](./01%20-%20Lab%20Architecture/SECLAB-Architecture.png)](./01%20-%20Lab%20Architecture/SECLAB-Architecture.svg)

The architecture represents the target environment, including planned cloud identity and security monitoring integrations.

[Architecture Documentation](./01%20-%20Lab%20Architecture/) · [Network Configuration](./01%20-%20Lab%20Architecture/Network-Configuration.md) · [Virtualization Configuration](./01%20-%20Lab%20Architecture/Virtualization-Configuration.md)

## Technical Focus Areas

| Discipline | Scope | Status |
|---|---|---|
| Active Directory | Domain services, authentication, Group Policy, DNS | Documented |
| Identity and Access Management | Joiner, Mover, Leaver (JML), role-based access control, least privilege, access reviews | In development |
| Help Desk Operations | Account support, incident management, troubleshooting, service requests | Planned |
| Security Operations | SIEM monitoring, alert triage, incident investigation and response | Planned |
| Cloud and Hybrid Identity | Microsoft Entra ID, hybrid identity, single sign-on, multifactor authentication | Planned |
| PowerShell and Automation | Identity provisioning, bulk administration, reporting and validation | In development |

## Project Documentation

- [Project Overview](./00%20-%20Project%20Overview/)
- [Lab Architecture](./01%20-%20Lab%20Architecture/)
- [Active Directory Case Studies](./02%20-%20Active%20Directory/)

## Environment

| Component | Technology |
|---|---|
| Domain | seclab.test |
| Virtualization | Fedora 44, KVM, QEMU, libvirt |
| Domain Controller | Windows Server 2025 |
| Endpoint | Windows 11 Enterprise |
| Directory Services | Active Directory Domain Services |
| Administration | PowerShell, RSAT, virt-manager |

---

*This portfolio documents a simulated enterprise environment using fictional identities. Case studies include implementation evidence, troubleshooting, validation results, and lessons learned.*

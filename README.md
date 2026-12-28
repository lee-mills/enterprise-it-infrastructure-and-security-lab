# Enterprise IT Infrastructure and Security Lab

A hands-on enterprise IT lab focused on Identity and Access Management (IAM), Active Directory administration, Security Operations (SOC), and IT Service Management (ITSM).

The lab uses a simulated corporate environment to demonstrate operational procedures, hybrid identity integration, automated alerting, and technical troubleshooting through documented case studies.

**Technologies:** Windows Server 2025, Windows 11 Enterprise, Active Directory Domain Services, Okta Identity Cloud (SAML 2.0, SCIM 2.0), ServiceNow (ITSM, REST API), Wazuh SIEM, Docker, Fedora Linux (KVM/QEMU), PowerShell, SSH, Remmina RDP.

## Lab Architecture

![Enterprise IT Infrastructure and Security Lab Architecture](./01%20-%20Lab%20Architecture/SECLAB-Architecture.png)

The architecture represents the integrated lab environment spanning on-premises Active Directory, cloud identity and automated provisioning (Okta), endpoint log ingestion and threat detection (Wazuh SIEM), and ITSM/SOC incident management (ServiceNow).

[Architecture Documentation](./01%20-%20Lab%20Architecture/) · [Network Configuration](./01%20-%20Lab%20Architecture/Network-Configuration.md) · [Virtualization Configuration](./01%20-%20Lab%20Architecture/Virtualization-Configuration.md)

## Technical Focus Areas

| Discipline | Scope | Status |
|---|---|---|
| Identity and Access Management | Okta Identity Cloud, AD Agent sync, SAML 2.0 SSO, SCIM 2.0 Joiner/Mover/Leaver (JML) provisioning, MFA | Implemented |
| Active Directory | Domain services, authentication, Group Policy, DNS, authoritative user and group management | Implemented |
| Security Operations (SOC) | Wazuh SIEM (Docker), endpoint log ingestion, threat detection, automated ServiceNow REST API alerting | Implemented |
| Help Desk Operations (ITSM) | ServiceNow ticket workflows, account support, remote endpoint troubleshooting via Remmina RDP | Active |
| PowerShell and Automation | Identity provisioning, bulk administration, reporting, and validation | In development |

## Project Documentation

- [Project Overview](./00%20-%20Project%20Overview/)
- [Lab Architecture](./01%20-%20Lab%20Architecture/)
- [Operational Documentation](./10%20-%20Operational%20Documentation/)

## Environment

| Component | Technology |
|---|---|
| Domain | `seclab.test` |
| Host & Virtualization | Fedora 44, KVM, QEMU, libvirt, virt-manager |
| Domain Controller (`DC01`) | Windows Server 2025 (AD DS, Okta AD Agent, Headless SSH/CLI) |
| Endpoint (`WS01`) | Windows 11 Enterprise (Domain-Joined, Wazuh Agent) |
| Cloud Identity Provider | Okta Identity Cloud (Universal Directory, MFA, SAML 2.0, SCIM 2.0) |
| ITSM & SOC Platform | ServiceNow (SAML SSO, SCIM 2.0, Incident & Change Management) |
| SIEM & Monitoring | Wazuh SIEM (Docker) |
| Administration & Remote Access | PowerShell, RSAT, Remmina RDP |

---

*This portfolio documents a simulated enterprise environment using fictional identities. Case studies include implementation evidence, troubleshooting, validation results, and lessons learned.*

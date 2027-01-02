# Enterprise IT Infrastructure and Security Lab

A hands-on enterprise IT lab focused on Identity and Access Management (IAM), Active Directory administration, Security Operations (SOC), and IT Service Management (ITSM).

The lab uses a simulated corporate environment to demonstrate operational procedures, hybrid identity integration, automated alerting, and technical troubleshooting through documented case studies.

**Technologies:** Windows Server 2025, Windows 11 Enterprise, Active Directory Domain Services, Okta Identity Cloud (SAML 2.0, SCIM 2.0), ServiceNow (ITSM, OAuth 2.0, REST API), Wazuh SIEM, Docker, Fedora Linux (KVM/QEMU), PowerShell, SSH, Remmina RDP.

## Lab Architecture

![Enterprise IT Infrastructure and Security Lab Architecture](./01-lab-architecture/SECLAB-Architecture.png)

The architecture represents the integrated lab environment spanning on-premises Active Directory, cloud identity and automated provisioning (Okta), endpoint log ingestion and threat detection (Wazuh SIEM), and ITSM/SOC incident management (ServiceNow).

[Architecture Documentation](./01-lab-architecture/) · [Network Configuration](./01-lab-architecture/Network-Configuration.md) · [Virtualization Configuration](./01-lab-architecture/Virtualization-Configuration.md)

## Case Studies

| Category | ID | Case Study | Key Controls & Technologies | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Active Directory** | `AD-002` | [Secure Remote Administration (OpenSSH)](./02-active-directory/ad-002-secure-remote-administration/) | PowerShell Policy-as-Code (`STD-001`), `CHG0030006`, Firewall Scoping, AD RBAC | Complete |
| **Identity & Access (IAM)** | `IAM-001` | [OAuth 2.0 M2M Authentication & Non-Human Identity](./03-identity-and-access-management/iam-001-oauth2-non-human-identity/) | Machine Identity (`svc_api_automation`), `CHG0030007`, OAuth 2.0 Client Credentials, ServiceNow Table API | Complete |
| **Identity & Access (IAM)** | `IAM-002` | Okta Hybrid Identity, SAML 2.0 SSO & SCIM 2.0 Provisioning | Okta AD Agent, SAML Federation, Automated JML Lifecycle | Planned |
| **Identity & Access (IAM)** | `IAM-003` | Privileged Access Revocation & Least-Privilege Validation | Offboarding `adm.manderson`, `GG_SSH_Admins` Removal, Access Verification | Planned |
| **Security Operations (SOC)** | `SOC-001` | Automated Threat Detection & ServiceNow Alerting | Wazuh SIEM (Docker), Endpoint Log Ingestion, REST API Incident Creation | Planned |
| **Help Desk (ITSM)** | `HD-001` | Enterprise Endpoint Support & Incident Lifecycle | ServiceNow ITSM, Remmina RDP, Active Directory Troubleshooting | Planned |

## Project Documentation

- [Project Overview](./00-project-overview/)
- [Lab Architecture](./01-lab-architecture/)
- [Operational Documentation](./10-operational-documentation/)

## Environment

| Component | Technology |
|---|---|
| Domain | `seclab.test` |
| Host & Virtualization | Fedora 44, KVM, QEMU, libvirt, virt-manager |
| Domain Controller (`DC01`) | Windows Server 2025 (AD DS, Okta AD Agent, Headless SSH/CLI) |
| Endpoint (`WS01`) | Windows 11 Enterprise (Domain-Joined, Wazuh Agent) |
| Cloud Identity Provider | Okta Identity Cloud (Universal Directory, MFA, SAML 2.0, SCIM 2.0) |
| ITSM & SOC Platform | ServiceNow (SAML SSO, SCIM 2.0, OAuth 2.0, Incident & Change Management) |
| SIEM & Monitoring | Wazuh SIEM (Docker) |
| Administration & Remote Access | PowerShell, RSAT, Remmina RDP |

---

*This portfolio documents a simulated enterprise environment using fictional identities. Case studies include implementation evidence, troubleshooting, validation results, and lessons learned.*

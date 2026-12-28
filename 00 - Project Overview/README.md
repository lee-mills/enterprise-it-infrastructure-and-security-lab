# Enterprise IT Infrastructure and Security Lab


## Project Overview

This lab simulates a unified enterprise IT environment integrating Identity and Access Management (IAM), Security Operations (SOC), and Help Desk Operations (ITSM). It demonstrates end-to-end operational workflows—including hybrid identity administration, endpoint support, threat detection, and formal ServiceNow ticketing—mirroring how modern IT and security teams collaborate in production.

## Objectives

1. Deploy Active Directory Domain Services, DNS, and Group Policy for the `seclab.test` domain.
2. Implement JML workflows for account provisioning, role changes, and deprovisioning, verifying removal of obsolete entitlements.
3. Enforce least privilege through role-based access control (RBAC), delegated administration, and separation of duties (SoD) checks.
4. Synchronize on-premises Active Directory identities and groups with Okta Identity Cloud via the Okta AD Agent and reconcile directory discrepancies.
5. Validate federated application Single Sign-On (SAML 2.0 SSO), automated user lifecycle provisioning (SCIM 2.0), multifactor authentication (MFA), and sign-on policies.
6. Configure endpoint log ingestion and threat detection in Wazuh SIEM (Docker), triaging alerts, assessing severity, and escalating confirmed incidents.
7. Manage access requests, changes, and automated security incidents in ServiceNow, tracking approvals, resolution, and service level agreement (SLA) targets.
8. Automate provisioning, configuration checks, and audit reporting with PowerShell, Bash, and REST/SCIM APIs.
9. Document expected and observed results, remediate control gaps, and retest each correction.
10. Support domain-joined endpoints and perform remote Help Desk troubleshooting via Remmina RDP, alongside secure headless server administration over SSH and PowerShell.

## Lab Architecture

Fedora 44 hosts two KVM/QEMU guests managed through libvirt. `DC01` runs Windows Server 2025 as the authoritative Active Directory domain controller and is administered headlessly via SSH and PowerShell, while `WS01` runs Windows 11 Enterprise as the domain-joined endpoint accessed via Remmina RDP for authentication, Help Desk support, and access testing.

The environment integrates on-premises Active Directory with Okta Identity Cloud for Universal Directory sync, MFA, SAML 2.0 SSO, and SCIM 2.0 automated provisioning into ServiceNow. Wazuh SIEM (running in Docker) ingests endpoint logs from `WS01`, performs threat detection, and routes qualifying alerts to ServiceNow via REST API for SOC and Help Desk triage.

## Core Competencies

| Practice | Evidence for review |
| --- | --- |
| Identity governance and administration (IGA) | Access certification decisions, entitlement comparisons, and proof of revocation |
| Hybrid identity | AD Agent synchronization results, SAML 2.0 SSO sign-in tests, and SCIM 2.0 provisioning logs |
| Security information and event management (SIEM) | Detection rules, correlated events, and true-positive or false-positive classifications |
| Incident response | Investigation timelines, relevant MITRE ATT&CK mappings, and escalation rationale |
| IT service management (ITSM) | Ticket history, change records, troubleshooting steps, and resolution verification |

## Project Deliverables

Each module pairs its procedures with sanitized evidence. Portfolio reports trace access decisions from approval through verification and security alerts from detection through case closure.

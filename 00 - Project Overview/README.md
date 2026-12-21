# Enterprise IT Infrastructure and Security Lab

Steven Lee Mills · December 20, 2026

## Project Overview

This lab connects identity and access management (IAM) with security operations center (SOC) investigations. Its primary goal is to verify that employees receive and retain only approved access throughout the Joiner, Mover, Leaver (JML) lifecycle. SOC analysts use the same identity records to distinguish authorized changes from suspicious activity.

## Objectives

1. Deploy Active Directory Domain Services, DNS and Group Policy for the `seclab.test` domain.
2. Implement JML workflows for account provisioning, role changes and deprovisioning. Verify removal of obsolete entitlements.
3. Enforce least privilege through role-based access control (RBAC), delegated administration and separation of duties (SoD) checks.
4. Synchronize selected identities with Microsoft Entra ID and reconcile discrepancies between directories.
5. Validate application single sign-on (SSO), multifactor authentication (MFA) and Conditional Access policies.
6. Configure log ingestion and event correlation in Wazuh. Triage alerts, assess severity and escalate confirmed incidents.
7. Manage access requests and incidents in ServiceNow, tracking approvals, resolution and service level agreement (SLA) targets.
8. Automate provisioning, configuration checks and audit reporting with PowerShell, Bash and Microsoft Graph.
9. Document expected and observed results, remediate control gaps and retest each correction.

## Lab Architecture

Fedora 44 hosts two KVM/QEMU guests managed through libvirt. DC01 runs Windows Server 2025. WS01 runs Windows 11 Enterprise and provides the endpoint for authentication and access testing.

The target design uses Entra ID for application SSO through SAML 2.0 and OpenID Connect (OIDC). Wazuh will correlate Fedora, Windows and Entra events and route qualifying alerts to ServiceNow.

## Core Competencies

| Practice | Evidence for review |
| --- | --- |
| Identity governance and administration (IGA) | Access certification decisions, entitlement comparisons and proof of revocation |
| Hybrid identity | Synchronization results, sign-in policy decisions and application authorization tests |
| Security information and event management (SIEM) | Detection rules, correlated events and true-positive or false-positive classifications |
| Incident response | Investigation timelines, relevant MITRE ATT&CK mappings and escalation rationale |
| IT service management (ITSM) | Ticket history, troubleshooting steps and resolution verification |

## Project Deliverables

Each module will pair its procedures with sanitized evidence. Portfolio reports will trace access decisions from approval through verification and security alerts from detection through case closure.

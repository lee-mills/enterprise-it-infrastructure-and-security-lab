# Enterprise IT Infrastructure and Security Lab — Architecture

![Enterprise IT Infrastructure and Security Lab Architecture](SECLAB-Architecture.png)

## Overview

This home lab is a hands-on environment built to practice core IT workflows across **Identity and Access Management (IAM)**, **Security Operations (SOC)**, and **Help Desk Operations (ITSM)**. Rather than studying these tools in isolation, the goal is to see how an on-premises Windows domain, a cloud Identity Provider, a SIEM, and a ticketing platform work together end-to-end.

Everything documented below is actively configured and verified in the lab.

---

## Core Infrastructure & Hybrid Identity

* **Fedora Linux Host (`virt-manager` / KVM):** Runs the local virtual machines and hosts the Docker environment. **Remmina** is used on the Fedora host for RDP access to manage the Windows VMs and practice Help Desk remote support tasks.
* **Active Directory (`DC01` — Windows Server 2025 Server Core):** Serves as the on-premises directory for the `seclab.test` domain. It manages domain-joined machines, Group Policy, and acts as the source of truth for user accounts and groups.
* **Okta Identity Cloud:** Acts as the cloud Identity Provider (IdP). The **Okta AD Agent** running on `DC01` syncs on-premises users and groups into Okta's Universal Directory, where MFA and authentication policies are managed.

---

## Verified Integrations

### 1. IAM: Single Sign-On & Automated Provisioning (Okta → ServiceNow)
* **SAML 2.0 SSO:** Users authenticate to the ServiceNow Personal Developer Instance (PDI) through Okta instead of managing separate local ServiceNow passwords.
* **SCIM 2.0 Lifecycle Management:** Connected Okta to ServiceNow's `/api/now/scim` endpoint using a dedicated machine service account (`svc_okta_scim` with `scim_admin` and `snc_basic_auth_api_access` roles) to handle API authentication cleanly without triggering interactive MFA prompts.
  * **Joiner flow verified:** Assigning a user in Okta automatically creates an active account in ServiceNow.
  * **Leaver flow verified:** Unassigning a user in Okta automatically deactivates their ServiceNow account.

### 2. Endpoint Administration & IT Service Management (`WS01` + Remmina + ServiceNow)
* **Windows 11 Workstation (`WS01`):** A domain-joined endpoint on `seclab.test` used to test end-user logins, Group Policy behavior, and common Help Desk troubleshooting scenarios.
* **Remote Administration:** Accessed from the Fedora host via Remmina RDP.
* **ITSM & Change Management:** ServiceNow serves as the central platform for tracking Help Desk tickets, security incidents, Configuration Items (CIs), and formal Change Management (`CHG`) workflows for system changes and upgrades.

### 3. Security Operations (`WS01` → Wazuh SIEM → ServiceNow)
* **Wazuh SIEM (Docker):** Collects endpoint logs from the Wazuh agent on `WS01` and monitors for suspicious activity (tested using simulated brute-force attacks with THC-Hydra).
* **Automated Incident Creation:** Integrated Wazuh with ServiceNow via REST API so high-priority security alerts automatically open incidents in the ServiceNow queue for triage.

---

## Related Documentation

* [Network Configuration](./Network-Configuration.md)
* [Virtualization Configuration](./Virtualization-Configuration.md)

[← Back to Home](../)

# Lab Architecture | seclab.test

**Enterprise IT Infrastructure and Security Lab** · Target architecture

The design centralizes workforce identity in Active Directory Domain Services (AD DS), extends application access through Microsoft Entra ID and routes security events to Wazuh for investigation. The diagram shows intended integrations. Deployment status and validation results belong in the corresponding technical modules.

[![Fedora hosts DC01 and WS01. Remmina provides remote access, Entra ID handles application sign-in, and Wazuh routes alerts to ServiceNow.](SECLAB-Architecture.png)](SECLAB-Architecture.svg)

## System boundaries and responsibilities

| Layer | Components | Responsibility |
| --- | --- | --- |
| Host management | Fedora 44, KVM/QEMU, libvirt, virt-manager | Manage VM configuration, storage and console access independently of guest authentication. |
| Domain services | DC01 · Windows Server 2025 | Provide DNS and domain authentication. Maintain user accounts, security groups and Group Policy for `seclab.test`. |
| Endpoint access | WS01 · Windows 11 Enterprise | Enforce workstation policy and remote sign-in rights. Remmina connects from Fedora over RDP. |
| Cloud identity | Entra Connect, Microsoft Entra ID | Synchronize selected directory objects and enforce cloud sign-in policies. |
| Security operations | Wazuh, ServiceNow | Correlate host, endpoint and identity events. Route qualifying alerts to incident records for triage and escalation. |

## Identity and access controls

AD DS is the source of authority for synchronized workforce identities. The design pairs the internal `seclab.test` namespace with a tenant-verified user principal name suffix for cloud sign-in.

Entra ID evaluates Conditional Access policies, including MFA requirements, and issues SAML assertions or OpenID Connect ID tokens to integrated applications. Application assignments control eligibility where required. Each application enforces permissions through its role and claim mappings.

## Operational acceptance criteria

| Control | Required evidence |
| --- | --- |
| Domain and remote access | Domain trust results and Windows logon events showing the outcome of permitted and denied RDP attempts. |
| Identity lifecycle | Directory change records, synchronization results and effective permissions before and after an access change. |
| Single sign-on | Entra sign-in logs and application results confirming session reuse, policy enforcement and denial of unauthorized access. |
| Incident traceability | A ServiceNow incident linked to its Wazuh alert and source events, including timestamps, affected identities and analyst disposition. |

## Availability constraint

DC01 and WS01 share one Fedora host. DC01 is the sole domain controller and DNS server. Host downtime interrupts both guests, and loss of DC01 interrupts live domain authentication and internal DNS resolution.

# SOP-001: Active Directory Baseline Structure and User Provisioning

* **Document ID:** SOP-001
* **Category:** Standard Operating Procedure / Identity Infrastructure
* **Applies To:** Active Directory Domain Services (`seclab.test`)
* **Owner:** Identity and Access Management (IAM) / Infrastructure Operations

---

## 1. Purpose & Scope
This procedure defines the repeatable, idempotent workflow for deploying and validating an Active Directory Organizational Unit (OU) hierarchy, Role-Based Access Control (RBAC) security groups, and user accounts from a structured data source (CSV). Built-in accounts (`Administrator`, `Guest`, `krbtgt`) and dedicated integration service accounts (e.g., `OktaService`) are out of scope and managed separately.

## 2. Directory Design & Naming Standards
All provisioned objects must conform to the following structural and naming conventions:

* **Organizational Units (OUs):** Corporate objects are organized under a dedicated top-level container (`OU=Corporate,<DomainDN>`) with child OUs for each department, `OU=Security Groups`, `OU=Workstations`, and `OU=Disabled Accounts`. Lab or isolated testing OUs reside at the domain root.
* **Security Groups:** Departmental and administrative access groups are created as **Global Security Groups** inside `OU=Security Groups,OU=Corporate,<DomainDN>` using the `GG_<DepartmentOrRole>` naming convention.
* **Standard User Accounts:** Formatted as `<first initial><last name>` (e.g., `jdoe`), placed in their respective departmental OU with the `Department` attribute populated.
* **Privileged Admin Accounts:** Formatted as `adm.<first initial><last name>` (e.g., `adm.jdoe`), placed in `OU=IT,OU=Corporate,<DomainDN>` to enforce separation of duties between daily-use and administrative identities.

## 3. Prerequisites
Before executing this procedure, verify:
1. An approved ServiceNow Change Request (`CHG`) referencing `SOP-001` is open.
2. The target provisioning data file (CSV) has been peer-reviewed for accurate `SamAccountName`, `DisplayName`, `Department`, `TargetOU`, and `Group` mappings.
3. Administrative access to the target Domain Controller (`DC01`) is established via authorized SSH/PowerShell session.

## 4. Execution Procedure
1. **Stage Input Data:** Place the approved provisioning CSV and idempotent PowerShell script in the designated administrative staging directory on `DC01`.
2. **Execute Provisioning Script:** Run the provisioning script against the target CSV. The script must evaluate each object before making changes:
   * **OUs & Security Groups:** Create only if missing; preserve existing objects and ACLs.
   * **User Accounts:** Create only if missing (assigning a temporary compliant password with `ChangePasswordAtLogon` enabled); leave existing accounts untouched to preserve live credentials, SIDs, and downstream Identity Provider (IdP) synchronization.
   * **Group Memberships:** Add missing group memberships without removing existing authorized members.
3. **Review Output:** Confirm all provisioning stages complete without terminating errors.

## 5. Verification & Change Closure
Before closing the Change Request, validate:
* All four provisioning stages (OUs, Security Groups, User Accounts, and Group Memberships) report **`PASS`**.
* Re-running the script against an already-provisioned domain reports zero drift and makes no unintended modifications.
* Capture execution output as evidence, attach it to the ServiceNow Change Record, and transition the ticket to `Closed`.

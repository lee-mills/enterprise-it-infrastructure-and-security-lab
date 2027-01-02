# IAM-001: OAuth 2.0 Machine-to-Machine (M2M) Authentication & Non-Human Identity

**Change Reference:** [CHG0030007-Change-Record.pdf](./CHG0030007-Change-Record.pdf)  
**Domain:** Identity and Access Management (IAM)  
**Platform:** ServiceNow (Personal Developer Instance) & Fedora Linux CLI  
**Status:** Implemented & Validated

---

## 1. Objective

Configure and validate a secure **Machine-to-Machine (M2M) OAuth 2.0 Client Credentials** authentication flow in ServiceNow for an automated CLI Knowledge Base publishing service. This eliminates interactive human credentials and static Basic Auth passwords from automation workflows by binding an OAuth 2.0 endpoint to a dedicated, least-privilege **Non-Human Identity (NHI)**.

---

## 2. Architecture & Security Controls

| Component | Configuration | Security Rationale |
| :--- | :--- | :--- |
| **Non-Human Identity** | `svc_api_automation` (`API Automation`) | Dedicated machine account separates automation audit trails from human administrators. |
| **Identity Type** | `Machine` | Explicitly classifies the account as non-human for governance and lifecycle tracking. |
| **Role Assignment** | `knowledge_admin`, `itil` | Enforces Principle of Least Privilege (PoLP); restricts API access to Knowledge Base and ITSM operations without granting full `admin`. |
| **Grant Type** | OAuth 2.0 `client_credentials` | Industry-standard M2M flow; issues short-lived Bearer tokens (1800s TTL) without user interaction. |
| **Change Governance** | `CHG0030007` | All configuration changes, system properties, and validation steps are tracked under a formal ServiceNow Change Request. |

---

## 3. Implementation Steps

### Step 1: Provision Non-Human Identity (`svc_api_automation`)
Created a dedicated machine account in ServiceNow (`sys_user`) with **Identity type** set to `Machine` and provisioned only the `knowledge_admin` and `itil` roles.

![Service Account Machine Identity](./screenshots/iam-001-01-svc-api-automation-machine-identity.png)

### Step 2: Enable Inbound Client Credentials Grant Type
The `glide.oauth.inbound.client.credential.grant_type.enabled` system property did not exist out of the box in the PDI. Created the property manually in `sys_properties.list`:

* **Name:** `glide.oauth.inbound.client.credential.grant_type.enabled`
* **Type:** `true | false`
* **Value:** `true`
* **Description:** `Enable OAuth 2.0 Client Credentials grant type for inbound API requests (CHG0030007)`

![Create OAuth Client Credentials System Property](./screenshots/iam-001-02-oauth-client-credentials-property.png)

### Step 3: Register OAuth 2.0 Inbound Integration Endpoint
Using the ServiceNow **Machine Identity Console** (*System OAuth → Application Registry → New Inbound Integration Experience → OAuth - Client credentials grant*), registered the inbound API endpoint:

* **Name:** `CLI KB Publishing Automation`
* **Provider Name:** `SECLAB CLI`
* **OAuth Application User:** `API Automation` (`svc_api_automation`)
* **Active:** `true`
* **Auth Scope:** Governed directly by `svc_api_automation`'s least-privilege roles.
* **Comments:** `OAuth 2.0 Client Credentials endpoint for CLI-based Knowledge Base publishing (CHG0030007)`

![OAuth Client Credentials Endpoint](./screenshots/iam-001-03-oauth-client-credentials-endpoint.png)

---

## 4. Validation & Testing

### 4.1 OAuth 2.0 Token Exchange
Tested the M2M token exchange from the Fedora Linux terminal against `/oauth_token.do` using `--data-urlencode` to safely handle special characters in the auto-generated client secret:

```bash
curl -s -X POST "https://<instance>.service-now.com/oauth_token.do" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-urlencode "grant_type=client_credentials" \
  --data-urlencode "client_id=<client-id>" \
  --data-urlencode 'client_secret=<client-secret>' | jq .
```

**Result:** ServiceNow returned a valid short-lived Bearer token (`"token_type": "Bearer"`, `"expires_in": 1798`).

### 4.2 Authenticated Table API Request
Validated end-to-end API authorization by querying the `kb_knowledge` table with the issued Bearer token:

```bash
curl -s -X GET "https://<instance>.service-now.com/api/now/table/kb_knowledge?sysparm_limit=1&sysparm_fields=number,short_description,workflow_state" \
  -H "Authorization: Bearer <access-token>" \
  -H "Accept: application/json" | jq .
```

**Result:** HTTP 200 OK; returned Knowledge Base record `KB0010038`, confirming `svc_api_automation` can authenticate via OAuth 2.0 and access the Knowledge Base Table API.

![OAuth API Validation](./screenshots/iam-001-04-oauth-api-validation.png)

---

## 5. Change Closure & Artifacts

Change Request **`CHG0030007`** was updated with implementation and validation evidence and closed with a **Close code** of `Successful`.

* **Change Record:** [`CHG0030007-Change-Record.pdf`](./CHG0030007-Change-Record.pdf)
* **Evidence Screenshots:** [`./screenshots/`](./screenshots/)

![CHG0030007 Closed](./screenshots/iam-001-05-chg0030007-closed.png)

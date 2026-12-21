# AD-001 — Enterprise Active Directory Domain Rename and Identity Continuity

**Simulated corporate rebranding · December 2026 · Identity and Access Management (IAM)**

I renamed a single-domain Active Directory forest from `helpdesk.test` to `seclab.test` and updated sign-in names for **10 users**. All 10 accounts retained their original security identifiers and direct memberships across **six security groups**. I verified domain sign-in with one representative user on the existing workstation.

## Business objective

Adopt the new corporate name while keeping employee accounts, group assignments and workstation trust intact. The key question was whether users could sign in under the new name with the same underlying identity.

## Results at a glance

| Control | Evidence after the change |
| --- | --- |
| Domain identity | The domain security identifier (SID) matched the baseline. The short domain name changed from `HELPDESK` to `SECLAB`. |
| User identities | All 10 accounts remained enabled. Each retained its username and SID and received a `@seclab.test` user principal name (UPN). |
| Group assignments | All 10 direct user-to-group assignments matched the baseline across six global security groups. |
| Workstation trust | WS01 reported membership in `seclab.test`. `Test-ComputerSecureChannel` returned `True`. |
| Authentication | On WS01, `whoami /upn` returned `smitchell@seclab.test` and the logon server was `DC01`. |
| Directory health | After legacy zone removal, `dcdiag /q` and `dcdiag /test:DNS /DnsAll /q` reported no errors. |

**Validation scope.** I compared all 10 accounts and their direct memberships. I tested interactive sign-in with one account. Application and file permissions were outside the test scope.

## Change planning and recovery

The lab included one Windows Server 2025 domain controller (DC01) and one Windows 11 Enterprise workstation (WS01). I recorded the domain SID, organizational units, user identities, group memberships and computer accounts before making changes.

I took offline snapshots of both virtual machines. I canceled the system state backup because of sustained disk contention. The snapshots shared the host disk, and I did not test a restore. For a production change, I would require an independent backup and a verified recovery procedure before proceeding.

## Implementation

1. **Prepare the namespace.** I created Active Directory–integrated Domain Name System (DNS) zones for `seclab.test` and `_msdcs.seclab.test`, then reviewed the proposed forest configuration with `rendom /showforest`.
2. **Rename the forest and domain.** From WS01, I uploaded the rename instructions, confirmed DC01 was ready and executed the change with `rendom`. I updated DC01’s primary computer name with `netdom` and repaired Group Policy references with `gpfixup`.
3. **Update sign-in names.** I previewed all 10 changes in the Corporate organizational unit, then used PowerShell to replace only the old UPN suffix. I queried the accounts again and compared SIDs and group memberships with the baseline.

```powershell
$Users | ForEach-Object {
    $NewUPN = $_.UserPrincipalName -replace '@helpdesk\.test$', '@seclab.test'
    Set-ADUser -Identity $_ -UserPrincipalName $NewUPN -ErrorAction Stop
}
```

## Troubleshooting and remediation

**WS01 passed its trust check while still using the old DNS suffix.** Active Directory listed the workstation as `WS01.helpdesk.test`. On WS01, the active suffix still showed `helpdesk.test`, while the persistent setting already contained `seclab.test`. After a restart, I verified the new computer name in Active Directory and confirmed that DC01 held an address record for `WS01.seclab.test` at `192.168.122.222`.

**The new DNS zones still referenced the old domain.** Service discovery correctly returned `dc01.seclab.test`, but a record review exposed two stale Start of Authority (SOA) contact fields and an outdated Name Server (NS) delegation for `_msdcs`. I corrected all three references, repeated the search, removed the legacy zones and reran the directory and DNS diagnostics.

## Lessons learned

A successful sign-in established that one user could authenticate. Comparing SIDs and group memberships established identity continuity across the full lab population. Checking the workstation name and DNS records separately caught configuration issues that the successful sign-in and trust check had missed.

## Selected evidence

<details>
<summary>1. Domain, forest and domain controller after the rename</summary>

![PowerShell shows seclab.test, the SECLAB short name, the domain SID and DC01.seclab.test](screenshots/AD-001-10-PostChange-Domain-Verification.png)

</details>

<details>
<summary>2. PowerShell update and verification of all 10 sign-in names</summary>

![All ten users have the new UPN suffix and remain enabled](screenshots/AD-001-14-UPN-Migration-Verification.png)

</details>

<details>
<summary>3. Domain authentication from WS01</summary>

![The smitchell session reports the new domain, UPN and DC01 logon server](screenshots/AD-001-16-PostChange-Domain-Authentication.png)

</details>

[Browse all 16 supporting screenshots](screenshots/)

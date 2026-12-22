# AD-001 — Enterprise Active Directory Domain Rename and Identity Continuity

**Identity and Access Management (IAM) · Simulated corporate rebranding · December 2026**

## Executive Summary

As part of a simulated corporate rebranding, the Active Directory forest and domain were renamed from `helpdesk.test` to `seclab.test`. The objective was to update employee sign-in names while preserving existing identities, security group memberships and workstation trust.

PowerShell automation updated the user principal names (UPNs) for all 10 accounts in the Corporate organizational unit. **All 10 accounts retained their original security identifiers (SIDs). All 10 direct memberships across six security groups matched the pre-change baseline.**

Post-change testing confirmed that WS01 retained its trust relationship with the renamed domain. A successful sign-in to WS01 with the existing account `smitchell@seclab.test` identified DC01 as the logon server. Final domain controller and Domain Name System (DNS) diagnostics reported no errors.

## Validation results

| Control | Verified outcome |
| --- | --- |
| Domain identity | The domain security identifier (SID) matched the baseline. The short domain name changed from `HELPDESK` to `SECLAB`. |
| User identities | All 10 accounts remained enabled and retained their usernames and SIDs. Each user principal name (UPN) ended in `@seclab.test`. |
| Group membership | All 10 direct assignments matched the baseline across six global security groups. |
| Workstation trust | WS01 reported membership in `seclab.test`. `Test-ComputerSecureChannel` returned `True`. |
| Interactive sign-in | On WS01, `whoami /upn` returned `smitchell@seclab.test`. The session identified DC01 as the logon server. |
| Directory and name resolution | After removal of the legacy zones, `dcdiag /q` and `dcdiag /test:DNS /DnsAll /q` reported no errors. |

**Scope of testing.** The account review covered all 10 users. Interactive sign-in testing covered one user. Application and file permissions were outside the scope of this exercise.

## Change planning and recovery

The lab consisted of one Windows Server 2025 domain controller (DC01) and one Windows 11 Enterprise workstation (WS01). The pre-change inventory recorded the domain SID, organizational units, user identities, group memberships and computer accounts.

Both virtual machines were shut down before snapshot creation. Sustained disk contention prompted cancellation of the system state backup. Both snapshots resided on the same physical disk, and no restore test took place. Recovery from a physical disk failure remained unverified.

## Implementation

1. **Domain Name System (DNS) preparation.** The new Active Directory–integrated zones covered `seclab.test` and `_msdcs.seclab.test`. A review of `rendom /showforest` confirmed the proposed forest name and both DNS application partitions.
2. **Forest and domain rename.** From WS01, `rendom` uploaded the rename instructions, verified DC01’s readiness and executed the change. The operation reported zero errors. The domain controller’s primary name changed to `DC01.seclab.test` using `netdom`, and `gpfixup` updated Group Policy references.
3. **Sign-in name updates.** A preview listed the current and proposed UPNs for all 10 Corporate accounts. The following PowerShell excerpt replaced the old suffix on the reviewed accounts. A second directory query verified the resulting sign-in names and account status.

```powershell
$Users | ForEach-Object {
    $NewUPN = $_.UserPrincipalName -replace '@helpdesk\.test$', '@seclab.test'
    Set-ADUser -Identity $_ -UserPrincipalName $NewUPN -ErrorAction Stop
}
```

## Troubleshooting and remediation

### Workstation trust passed while the old DNS suffix remained active

Active Directory still listed `WS01.helpdesk.test` after the secure channel test passed. On WS01, the active DNS suffix was `helpdesk.test`, while the persistent setting already contained `seclab.test`.

A restart applied the pending suffix. Active Directory then listed `WS01.seclab.test`, and the DNS zone on DC01 contained the workstation’s address record at `192.168.122.222`.

### Service discovery succeeded despite three stale DNS references

The directory service lookup returned `dc01.seclab.test`. A separate review of both new zones identified two Start of Authority (SOA) contact fields and one Name Server (NS) delegation that still referenced the former domain.

Both SOA contacts changed to `hostmaster.seclab.test`, and the parent zone’s `_msdcs` delegation changed to `dc01.seclab.test`. A repeat search found no remaining references to the old domain in either new zone. Removal of the legacy zones preceded the final diagnostic checks.

## Lessons learned

- **Identity continuity and authentication required separate tests.** Comparing SIDs and memberships established continuity across the account population. The interactive sign-in demonstrated authentication for one user.
- **Workstation trust alone did not establish DNS consistency.** Comparing the active suffix, directory computer record and DNS address record exposed the discrepancy.
- **Recovery planning must account for shared storage.** A production change plan should include an independent system state backup and a tested restoration procedure.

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

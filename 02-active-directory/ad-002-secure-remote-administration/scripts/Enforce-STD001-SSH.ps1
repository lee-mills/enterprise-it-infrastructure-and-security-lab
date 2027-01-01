<#
.SYNOPSIS
    Enforces STD-001 (KB0010003): Secure Remote Administration of Windows Server (OpenSSH).
.DESCRIPTION
    Idempotently applies and validates host firewall scoping, AD RBAC group membership,
    multi-user key-only sshd_config policy, host key ACLs, and sshd service state.
    Includes pre-flight key file verification and automatic sshd_config rollback on validation failure.
.NOTES
    Standard : STD-001 (KB0010003)
    Change   : CHG0030006
    Target   : DC01.seclab.test
#>

#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory

[CmdletBinding()]
param (
    [string]$LocalIP         = "192.168.122.10",
    [string]$JumpHostIP      = "192.168.122.1",
    [string]$DomainNetBIOS   = "seclab",
    [string]$SshGroupName    = "GG_SSH_Admins",
    [hashtable]$AuthorizedUsers = @{
        "adm.manderson" = "C:/ProgramData/ssh/adm.manderson_authorized_keys"
        "administrator" = "C:/ProgramData/ssh/administrator_authorized_keys"
    },
    [string]$ConfigPath      = "$env:ProgramData\ssh\sshd_config"
)

$ErrorActionPreference = "Stop"
$Results = [System.Collections.Generic.List[PSCustomObject]]::new()

Write-Host "`n=== Enforcing STD-001 (KB0010003) on $env:COMPUTERNAME ===" -ForegroundColor Cyan

# -------------------------------------------------------------------------
# 0. Pre-Flight Validation (Verify Key Files Exist Before Any Changes)
# -------------------------------------------------------------------------
foreach ($Entry in $AuthorizedUsers.GetEnumerator()) {
    $WindowsKeyPath = $Entry.Value -replace "/", "\"
    if (-not (Test-Path -Path $WindowsKeyPath -PathType Leaf)) {
        throw "Pre-flight check failed: Authorized keys file not found for '$($Entry.Key)' at '$WindowsKeyPath'. Aborting without changes."
    }
}

# -------------------------------------------------------------------------
# 1. Network Access Restriction (Windows Firewall)
# -------------------------------------------------------------------------
$RuleName = "OpenSSH-Server-In-TCP"
$Rule = Get-NetFirewallRule -Name $RuleName -ErrorAction SilentlyContinue

if (-not $Rule) {
    New-NetFirewallRule -Name $RuleName `
        -DisplayName "OpenSSH SSH Server (sshd)" `
        -Enabled True -Direction Inbound -Protocol TCP -Action Allow `
        -LocalPort 22 -Profile Domain -LocalAddress $LocalIP -RemoteAddress $JumpHostIP | Out-Null
    $FwStatus = "Created & Scoped"
} else {
    Set-NetFirewallRule -Name $RuleName `
        -Enabled True -Profile Domain -LocalAddress $LocalIP -RemoteAddress $JumpHostIP | Out-Null
    $FwStatus = "Verified & Scoped"
}

$Results.Add([PSCustomObject]@{
    Control = "1. Host Firewall (TCP/22)"
    Status  = "PASS"
    Details = "$FwStatus (Domain profile, $JumpHostIP -> $LocalIP)"
})

# -------------------------------------------------------------------------
# 2. Identity & RBAC (Active Directory Group)
# -------------------------------------------------------------------------
try {
    $null = Get-ADGroup -Identity $SshGroupName -ErrorAction Stop
    $GroupStatus = "Verified"
} catch {
    New-ADGroup -Name $SshGroupName -GroupScope Global -GroupCategory Security `
        -Description "Authorized OpenSSH administrators per STD-001 (KB0010003)"
    $GroupStatus = "Created"
}

$CurrentMembers = (Get-ADGroupMember -Identity $SshGroupName).SamAccountName
$AddedUsers = @()

foreach ($User in $AuthorizedUsers.Keys) {
    if ($CurrentMembers -notcontains $User) {
        Add-ADGroupMember -Identity $SshGroupName -Members $User
        $AddedUsers += $User
    }
}

$MemberStatus = if ($AddedUsers.Count -gt 0) {
    "Added: $($AddedUsers -join ', ')"
} else {
    "All $($AuthorizedUsers.Count) users compliant"
}

$Results.Add([PSCustomObject]@{
    Control = "2. AD RBAC ($SshGroupName)"
    Status  = "PASS"
    Details = "$GroupStatus ($MemberStatus)"
})

# -------------------------------------------------------------------------
# 3. OpenSSH Policy (sshd_config) with Safe Rollback
# -------------------------------------------------------------------------
$DesiredLines = [System.Collections.Generic.List[string]]@(
    "Port 22",
    "PubkeyAuthentication yes",
    "PasswordAuthentication no",
    "AuthenticationMethods publickey",
    "AuthorizedKeysFile none",
    "AllowGroups $($DomainNetBIOS.ToLower())\$($SshGroupName.ToLower())"
)

foreach ($Entry in ($AuthorizedUsers.GetEnumerator() | Sort-Object Name)) {
    $DesiredLines.Add("")
    $DesiredLines.Add("Match User $($DomainNetBIOS.ToLower())\$($Entry.Key.ToLower())")
    $DesiredLines.Add("    AuthorizedKeysFile $($Entry.Value)")
}

$DesiredConfig = ($DesiredLines -join "`r`n").Trim()
$CurrentConfig = if (Test-Path $ConfigPath) {
    ((Get-Content -Path $ConfigPath -Raw) -replace "`r?`n", "`r`n").Trim()
} else {
    ""
}

$ConfigChanged = $false
$BackupPath = $null

if ($CurrentConfig -ne $DesiredConfig) {
    $BackupPath = "$ConfigPath.bak_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    if (Test-Path $ConfigPath) { Copy-Item -Path $ConfigPath -Destination $BackupPath -Force }

    # Write ASCII with consistent Windows CRLF line endings
    Set-Content -Path $ConfigPath -Value $DesiredLines -Encoding Ascii
    $ConfigChanged = $true
}

# Validate syntax safely without ErrorActionPreference='Stop' aborting before rollback
$PrevErrorAction = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$ValidationOutput = & sshd -t 2>&1
$ValidationExitCode = $LASTEXITCODE
$ErrorActionPreference = $PrevErrorAction

if ($ValidationExitCode -ne 0) {
    if ($ConfigChanged -and $BackupPath -and (Test-Path $BackupPath)) {
        Copy-Item -Path $BackupPath -Destination $ConfigPath -Force
    }
    throw "sshd -t validation failed (exit code $ValidationExitCode): $ValidationOutput. Restored previous sshd_config."
}

$Results.Add([PSCustomObject]@{
    Control = "3. sshd_config Policy"
    Status  = "PASS"
    Details = if ($ConfigChanged) { "Updated & validated ($($AuthorizedUsers.Count) users)" } else { "Compliant (no drift detected)" }
})

# -------------------------------------------------------------------------
# 4. Host Key ACLs & Service State
# -------------------------------------------------------------------------
$HostKeys = Get-ChildItem "$env:ProgramData\ssh\ssh_host_*_key" -ErrorAction SilentlyContinue
foreach ($Key in $HostKeys) {
    $null = icacls $Key.FullName /inheritance:r /grant:r "NT AUTHORITY\SYSTEM:(F)" "BUILTIN\Administrators:(F)"
}

Set-Service -Name sshd -StartupType Automatic
if ($ConfigChanged -or (Get-Service sshd).Status -ne "Running") {
    Restart-Service -Name sshd -Force
    $SvcStatus = "Restarted (Automatic)"
} else {
    $SvcStatus = "Running (Automatic)"
}

$Results.Add([PSCustomObject]@{
    Control = "4. Host Keys & sshd Service"
    Status  = "PASS"
    Details = "$($HostKeys.Count) host keys locked down; sshd $SvcStatus"
})

# -------------------------------------------------------------------------
# Compliance Output
# -------------------------------------------------------------------------
$Results | Format-Table -AutoSize
Write-Host "STD-001 enforcement complete.`n" -ForegroundColor Green

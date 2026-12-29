# Network Configuration | seclab.test

**Enterprise IT Infrastructure and Security Lab** · Lab Architecture

DC01 and WS01 share a private IPv4 subnet on the Fedora host. Libvirt provides DHCP and outbound NAT. DC01 provides DNS for Active Directory, allowing WS01 to locate domain services independently of its DHCP lease.

## IPv4 addressing

| Component | Configuration | Function |
| --- | --- | --- |
| libvirt network | `default` · `virbr0` · `192.168.122.0/24` | Virtual bridge connecting both guests |
| Fedora host | `192.168.122.1` | Default gateway and DHCP server |
| DHCP pool | `192.168.122.100` – `192.168.122.254` | Dynamic guest addresses |
| DC01 | `192.168.122.10/24` · static | Domain controller and DNS server |
| WS01 | DHCP · DNS set to `192.168.122.10` | Domain workstation |

DC01’s static address falls outside the DHCP pool. WS01 retains automatic IP configuration with a manual DNS override. Its observed lease, `192.168.122.222`, can change. Use the hostname and event timestamp to correlate workstation activity with lease records.

## Access and service boundaries

- **Guest connectivity** — DC01 and WS01 communicate directly across the bridge. Outbound traffic uses host NAT. The shared subnet provides no isolation between guests.
- **Remote administration** — Remmina on the Fedora host connects to DC01 and WS01 over RDP through the private bridge. This path requires no external port forwarding.
- **Service dependency** — DC01 is the sole DNS resolver configured on WS01. Loss of DC01 can interrupt name resolution and domain discovery even when the gateway remains reachable.

## Validation record

| Check | Evidence | Status |
| --- | --- | --- |
| WS01 DNS configuration | Ethernet reported `192.168.122.10` as its IPv4 DNS server. | Verified |
| WS01 to DC01 connectivity | Four ICMP replies, 0% loss, 1 ms average round trip. | Verified |
| Domain discovery | LDAP SRV lookup returns `dc01.seclab.test`, resolving to `192.168.122.10`. | Verified |
| Domain trust | Workstation secure channel returns `True` on `seclab.test`. | Verified |

Run on WS01 in elevated PowerShell to verify domain discovery and trust:

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.seclab.test
Resolve-DnsName -Type A dc01.seclab.test
Test-ComputerSecureChannel -Verbose
```

---

[← Back to Lab Architecture](./) · [Home](../)

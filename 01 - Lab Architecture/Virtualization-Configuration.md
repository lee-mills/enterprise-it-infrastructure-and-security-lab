# Virtualization Configuration | seclab.test

**Enterprise IT Infrastructure and Security Lab** · Lab Architecture

Fedora 44 hosts two Windows virtual machines using KVM and QEMU. Libvirt manages both guests through the system connection (`qemu:///system`). Separate guests allow administrators to test domain policy on WS01 and compare workstation events with authentication records on DC01.

## Virtual machine inventory

| Guest | Operating system | RAM | Virtual disk | Assigned role |
| --- | --- | ---: | ---: | --- |
| DC01 | Windows Server 2025 Evaluation (Server Core) | 4 GiB | 60 GiB | Domain controller and DNS server |
| WS01 | Windows 11 Enterprise Evaluation | 6 GiB | 80 GiB | Domain workstation and access validation |

DC01 runs headless Server Core to minimize the attack surface and reduce resource overhead. Both guests use the libvirt `default` network on `virbr0`. [Network Configuration](Network-Configuration.md) documents addressing, DNS, and connectivity checks.

## Management and storage boundaries

- **Administrative access** — Fedora administrators manage VM configuration and power state through `virsh` or virt-manager. The SPICE console in virt-viewer remains available when guest networking fails. Windows sign-in still applies.
- **Remote access** — Remmina on the Fedora host connects to DC01 and WS01 over RDP across the private guest network.
- **Storage** — The default pool uses a 200 GiB ext4 partition mounted at `/var/lib/libvirt/images`. The table lists virtual capacity. QCOW2 files consume physical storage as data is written.
- **Recovery** — DC01 writes to the overlay `DC01.DC01-AD-Baseline`, which depends on `DC01.qcow2`. Preserve both files and their backing relationship. A host or disk failure can affect both guests.

## Validation record

| Check | Recorded evidence | Status |
| --- | --- | --- |
| Storage migration | Fedora reported the ext4 mount on `/dev/sda5`. Both guests booted from the relocated storage. | Verified |
| DC01 disk chain | `qemu-img info --backing-chain` resolved the overlay to the 60 GiB base disk. | Verified |
| WS01 integration | Windows reported running QEMU and SPICE agents. Clipboard transfer succeeded. | Verified |
| Independent recovery | Restore both guests from separate backup storage and verify startup on an isolated network. | Pending |

Repeat the inventory checks on Fedora with either guest running or powered off:

```bash
findmnt --mountpoint /var/lib/libvirt/images -o TARGET,SOURCE,FSTYPE
for vm in DC01 WS01; do
    virsh -c qemu:///system dominfo "$vm"
    virsh -c qemu:///system domblklist "$vm" --details
done
```

---

[← Back to Lab Architecture](./) · [Home](../)

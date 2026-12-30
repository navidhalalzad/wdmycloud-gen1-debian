# Firmware Architecture

## 1. Responsibility

This repository provides the device-specific Linux platform for WD My Cloud Gen1. It is intentionally separate from the Rynas management application.

## 2. Boot and System Layout

The platform targets the original WD My Cloud Gen1 boot environment:

- Barebox bootloader and existing board boot flow.
- Kernel image and boot scripts in the device boot partitions.
- A small Debian 13 armhf system root on the existing system RAID layout.
- A separate data partition mounted as the data volume.
- A RAM-based recovery environment that can be loaded through the device's network recovery mechanism.

The exact partition map and device paths must be checked against the target before any write. Never assume that a disk name observed on a build host is the NAS disk.

## 3. Build Pipeline

The documented pipeline separates:

1. Kernel and module build.
2. Boot script generation.
3. Static installer and recovery tools.
4. Installer initramfs.
5. Recovery kernel and startup scripts.
6. Debian root filesystem creation.
7. Release assembly and checksum generation.
8. Release validation.

See [BUILDING.md](BUILDING.md) for the current scripts and artifacts.

## 4. Runtime Services

The base platform integrates standard Debian services and tools, including:

- OpenSSH for administration.
- Samba for SMB file sharing.
- rsync daemon for backup target functionality.
- smartmontools for disk health monitoring.
- chrony for time synchronization.
- nftables for host firewall policy.
- wsdd2 for Windows network discovery.
- A small status page.

The enabled service set and actual resource consumption must be measured on the reference hardware.

## 5. Recovery Model

The recovery environment runs from RAM and is intended to provide a diagnostic and repair shell without automatically writing to the internal disk. Individual commands can still modify disks, RAID metadata or filesystems; operators must verify every target and mount mode.

See [RECOVERY.md](RECOVERY.md).

## 6. Rynas Integration Boundary

Rynas Legacy is installed as an application layer on top of this Debian platform. This repository does not own:

- Rynas Rust workspace changes.
- Rynas feature selection or ARM compatibility patches.
- Rynas UI and API behavior.
- Rynas authentication and application-level authorization.
- Rynas resource benchmarks.

Those belong in https://github.com/navidhalalzad/rynas-legacy.

Integration documentation must identify the exact Debian firmware revision, Rynas commit, service configuration and tested hardware. A successful Rynas startup does not by itself validate every firmware feature or every firmware release.

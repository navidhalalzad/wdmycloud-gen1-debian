# Firmware Project Status

**Last updated:** 2026-12-30  
**Repository:** wdmycloud-gen1-debian  
**Reference device:** WD My Cloud Gen1 (2013, single-bay)  
**Target OS:** Debian GNU/Linux 13 (trixie), armhf  
**Mainline kernel target:** Linux 6.18.66

## Purpose and Scope

This repository is the device-specific Debian firmware and recovery implementation for WD My Cloud Gen1. It owns the boot chain integration, kernel configuration and patches, installer and recovery initramfs, root filesystem assembly, device-specific services, release checks and recovery procedures.

It is not the Rynas NAS management product repository. Rynas is a separate application layer that can be installed and validated on top of a supported Debian platform.

## Current Implementation

The repository contains:

- ARMv7 / armhf kernel build and device configuration.
- Barebox-compatible boot scripts.
- Debian 13 minimal root filesystem assembly.
- Installer and RAM-based network recovery environment.
- Samba, rsync, SMART monitoring, chrony, status page and nftables integration.
- Release artifact generation, checksums and stripped-binary checks.
- Documentation for build, installation, backup and recovery.

The default kernel line is 6.18.66. The experimental Linux 7.4 port remains explicitly unvalidated on physical hardware and must not be described as supported.

## Hardware Evidence

The related hardware-validation repository records a WD My Cloud Gen1 running Debian 13.8 (armhf) and Linux 6.18.66, with normal boot, SSH, HTTP, SMB and rsync service observations, network recovery and first-boot SSH repair.

See: https://github.com/navidhalalzad/wdmycloud-gen1-debian13-hardware-validation

The one-shot installer and initramfs path was exercised on the reference device: Debian 13 was installed and booted, while the data partition remained intact. The first boot exposed an SSH host-key ordering defect; SSH was repaired manually and normal login was then validated. This is real end-to-end installation evidence for the tested revision, but it does not prove that a fresh image rebuilt with the SSH correction will pass first-boot and reboot regression tests. Nor does it validate every future artifact generated from the current repository revision.

## Open Pull Requests and Required Work

### SSH first-boot host-key ordering

Upstream contribution: https://github.com/frebergguru/wdmycloud-gen1-debian/pull/2

The change ensures host keys are generated before sshd configuration validation. The repaired running device was validated, but a fresh install from an image rebuilt with the patch and a reboot regression test remain required.

### Unique image credentials

Security remediation: https://github.com/navidhalalzad/wdmycloud-gen1-debian/pull/1

The non-destructive credential-input regression checks have passed in an isolated test copy: shell syntax, missing-credential rejection, newline rejection and rootfs-only Docker environment forwarding. A clean image build, generated-image credential inspection and fresh-target installation test are still pending. See the security PR for current test evidence.

The current default branch must be treated as containing a shared credential-provisioning weakness until the remediation is reviewed, tested and merged. Do not distribute or deploy images from the unremediated default branch on an untrusted or production network.

The remediation requires unique build-supplied root and Samba credentials. A clean full build and a fresh-image credential test are still required. Keep secrets out of Git, logs and release artifacts.

## Release Readiness Gates

A release must not be called production-ready until all of the following are satisfied:

1. Build from a clean checkout using documented toolchain versions.
2. Confirm all required environment variables and credentials are handled safely.
3. Run the full release validation suite and preserve the logs.
4. Verify artifact hashes and architecture metadata.
5. Test the installer on a separate test target or disposable disk.
6. Verify first boot, SSH host-key generation and host-key persistence across reboot.
7. Verify network firewall behavior and credential rotation.
8. Test recovery from RAM without writing to the disk unintentionally.
9. Verify user-data preservation and document any destructive operation explicitly.
10. Publish a manifest with source commit, kernel source revision, build date and artifact hashes.

## Repository Boundary

- This repository owns firmware, boot, kernel, installer, recovery and base Debian integration.
- The hardware-validation repository owns independent test procedures, factual device evidence and recovery observations.
- Rynas Legacy owns the NAS management application, ARM compatibility patches, UI and application-level validation.

Keep these boundaries explicit. Link to evidence and related repositories rather than copying their full source trees.

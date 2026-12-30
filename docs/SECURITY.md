# Firmware Security and Release Policy

**Status:** Required before distributing a production image.

## Credential Provisioning

The firmware image must not contain a repository-known shared root or Samba password.

The security remediation is tracked in:
https://github.com/navidhalalzad/wdmycloud-gen1-debian/pull/1

Until that change is reviewed, merged and validated, the default branch must not be used to produce a production or publicly distributed image.

The non-destructive input regression checks for the proposed change have passed in an isolated test copy. A clean rootfs/full release build, generated-image credential inspection and fresh-target first-boot test remain outstanding; the change is not yet a production release gate pass.

Requirements:

- Require unique initial credentials at build time or use a secure first-boot enrollment flow.
- Never commit credential values.
- Never echo secrets to build logs or command-line diagnostics.
- Ensure CI uses its secret store and masks values.
- Force the initial root password to be changed at first login.
- Require the operator to rotate the Samba password after installation unless a tested enrollment flow enforces it.
- Document credential reset and recovery procedures.

## SSH Host Keys

SSH host private keys must be generated uniquely on the target device. Never ship a shared host private key in an image.

The first-boot sequence must generate host keys before validating and starting sshd. Preserve sshd configuration validation; do not bypass it.

The proposed upstream correction is tracked at:
https://github.com/frebergguru/wdmycloud-gen1-debian/pull/2

A fresh-image first-boot test and a reboot test are required before release.

## Network Exposure

- Restrict management and file-sharing services to explicitly trusted networks.
- Verify firewall rules from both an allowed client and an untrusted network.
- Do not assume that a private address alone provides adequate access control.
- Do not publish real device addresses, MAC addresses, disk serials, host keys, credentials or backup paths.

## Destructive Operations

Operations that repartition, format, replace a kernel, overwrite boot partitions or modify the data filesystem must:

- Identify the exact target device.
- Explain the effect and data-loss risk.
- Verify backups and checksums where applicable.
- Require explicit operator confirmation.
- Provide a documented recovery path.
- Never run automatically as part of a routine status check.

## Release Evidence

Every published release must include:

- Source commit SHA.
- Kernel source commit or tag.
- Build environment and toolchain versions.
- Build and validation logs.
- SHA-256 checksums.
- Supported hardware and ABI.
- Known limitations and unverified features.
- Recovery instructions.

A successful compilation is not proof of successful boot, and a successful boot is not proof of complete feature or security validation.

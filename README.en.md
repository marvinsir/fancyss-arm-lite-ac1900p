[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Wiki](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/wiki)

# FancySS ARM Lite 3.7.1 · RT-AC1900P compatibility patch R1

**Latency tests pass, but FancySS suspends itself during startup.** On the router we tested, the firmware’s curl connected directly to the destination even when told to use SOCKS5. The installer had selected that copy of curl because its feature list included `HTTPS-proxy`.

R1 gives FancySS its own statically linked curl. It leaves the firmware’s curl in place and keeps TLS certificate verification and the startup check enabled.

## Is this patch for your router?

We have one successful report on an **ASUS RT-AC1900P running KoolCenter Merlin 386.2_0, Linux 2.6.36.4brcmarm, armv7l**. Other models, firmware versions and long-term reliability remain untested. Do not install this package on HND, ARM64 or Merlin 380 systems.

Before installing R1, turn off FancySS. Run the first two commands over SSH on the router. If the second command shows a listener on port 23456, stop here. Otherwise, run the third command. It uses only loopback addresses.

```sh
ls -l /koolshare/bin/curl-fancyss
netstat -lnt | grep ':23456 '
env -i /usr/sbin/curl -q -v --socks5-hostname 127.0.0.1:23456 --noproxy '' --connect-timeout 3 --max-time 5 -I https://127.0.0.1:2/
```

Read the **first `Trying` line**. Both ports may refuse connections. The port number tells you which path curl took.

| Port | What it means |
|---|---|
| 2 | curl tried the destination directly. If the symlink above points to `/usr/sbin/curl`, this matches the reported problem. |
| 23456 | curl tried the requested proxy. This test did not reproduce the fault. Investigate the node and startup logs before installing R1. |

## Download and verify

1. Sign in to GitHub and open [Build R1](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/actions/workflows/build.yml). Choose a successful run and download **R1** under **Artifacts**.
2. Extract the outer ZIP once. Keep **`fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz`** intact. If the artifact has expired, follow the build instructions below.
3. Check the SHA-256 of the **tar.gz** file. In Windows PowerShell, run `Get-FileHash .\fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz -Algorithm SHA256` in the download folder. Stop if the result differs from the value below.

```text
986eb80051561a1341c737d77de8c53f8abf4985792f0b7e872c44ee66e11acc
```

## Install, test and roll back

1. Export your FancySS settings and save them privately. Download the [original ARM Lite 3.7.1 package](https://raw.githubusercontent.com/hq450/fancyss/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2/packages/fancyss_arm_lite.tar.gz) for recovery. Check the free space on JFFS.
2. Turn off FancySS. In **Software Center → Offline installation** (软件中心 → 离线安装), upload the R1 tar.gz over the existing installation. If the preflight check fails, stop and keep the error message.
3. Refresh the page and start FancySS. The version still reads **3.7.1**. Look for `[AC1900P R1]` in the startup log. A curl exit code of 0 and HTTP 2xx or 3xx mean the check passed. Test both a proxied site and a site that should connect directly.
4. To roll back, turn off FancySS and use the same offline installer to reinstall the original package. Restore your settings if needed. The original problem may return. Online updates can overwrite R1.

## Rebuild from the pinned packages

On Linux with Bash, GNU tar, gzip, xz, patch, curl, awk and coreutils, run this from the repository root on your computer.

```sh
bash build.sh
```

The script verifies the [pinned FancySS package](https://github.com/hq450/fancyss/tree/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2), the [static-curl 8.24.0 linux-armv5-musl archive](https://github.com/stunnel/static-curl/releases/tag/8.24.0) and its executable. It applies the installer and logging changes, checks the file manifest and verifies the final SHA-256. It reuses the upstream Xray binary.

R1 was tested with a local SOCKS5 endpoint and an HTTPS 204 response under QEMU user-mode emulation on Cortex-A9 with VFP and NEON disabled, and on ARM926. These tests cannot reproduce every firmware or kernel behavior.

[Report a problem](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/issues) with your router model, firmware, plugin version and redacted error codes. Never post passwords, subscription URLs, UUIDs or full configurations. The patch and build script are GPL-3.0. Upstream components retain their respective licenses.

[FancySS](https://github.com/hq450/fancyss) · [#33587](https://github.com/hq450/fancyss/issues/33587) · [#34019](https://github.com/hq450/fancyss/issues/34019) · [R1 patch](r1.patch) · [GPL-3.0](LICENSE)

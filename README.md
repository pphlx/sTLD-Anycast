# sTLD Anycast — Sovereign Web Resolver Releases 🌐🛡️

> **Official Binary Distribution & Auto-Start Releases for sTLD Anycast**  
> Direct Client-to-Origin Sockets • Zero Cloud Relay Bandwidth ($0.00) • RFC 9460 Authority Anchored

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Release: v1.0.1](https://img.shields.io/badge/Release-v1.0.1-success.svg)](https://github.com/pphlx/sTLD-Anycast/releases)
[![Relay Bandwidth: $0.00](https://img.shields.io/badge/Relay_Bandwidth-$0.00_(Zero_Cloud_Cost)-success)](https://pphlx.org)

---

## 1. What is sTLD Anycast?

**sTLD Anycast** is a lightweight local background daemon that resolves any Sovereign Top-Level Domain directly from your browser with **zero cloud relay**, **zero whitelisting**, and **zero paywall**.

* **Universal Sovereign Access**: Open to any sovereign namespace (`*.pphlx`, `*.brand`, `*.crypto`, `*.anything`). No gatekeepers, no whitelists, and no paywalls.
* **Strict .com Anchor (Core Protocol)**: Anchors authority strictly against authoritative `.com` domains using RFC 9460 HTTPS records (`ipv4hint` / `ipv6hint`) and A/AAAA records.
* **Direct P2P Splicing**: Bypasses cloud VPN bottlenecks. Webpage data, images, and videos stream directly between your computer and the origin web server (`<origin-ip>:443`).
* **Silent Auto-Start on Boot**: Installs as a persistent background service. Never requires manual launching after reboot.
* **100% Green SSL Padlock**: Pulls and registers the live **ZeroTrustSSL Stateless Root CA (G2)** into your operating system trust store with zero complex terminal prompts.

```
[ Google Chrome / Edge / Any Browser ]
           │
           │ (Universal Sovereign PAC: PROXY 127.0.0.1:53535)
           ▼
[ sTLD Anycast Daemon (127.0.0.1:53535) ]
           │
           ├─► RFC 9460 HTTPS Discovery: "Where is stld.pphlx?"
           │   Query Authoritative Anchor: "stld.pphlx.com" / "pphlx.com"
           │   Cached locally for 48 Hours
           │
           └─► DIRECT P2P SOCKET ($0 Cloud Bandwidth)
           ▼
[ Sovereign Origin Server (<origin-ip>:443) ]
           │
           ▼
[ Clean Sovereign Page with Green SSL Padlock 🔒 ]
```

---

## 2. Quick-Start Installation

### 🪟 Windows (Recommended: 1-Click GUI Installer)
1. Download **[`sTLD-Anycast-Setup.exe`](https://github.com/pphlx/sTLD-Anycast/releases/latest/download/sTLD-Anycast-Setup.exe)**.
2. Double-click to run. It automatically:
   * Installs to `C:\Program Files\sTLD Anycast` (or `%LocalAppData%\Programs\sTLD-Anycast`).
   * Creates Start Menu and Desktop shortcuts for instant relaunching.
   * Registers into **Windows Settings > Apps > Installed apps** (and `appwiz.cpl`) with a clean 1-click uninstaller.
   * Enables silent auto-start on Windows boot via Registry (`HKCU\...\Run` & `HKLM`) and Task Scheduler.
   * Imports the live **ZeroTrustSSL Root CA (G2)** into Windows Trusted Root Authorities.
   * **Starts running immediately in your Windows System Tray (zero console/terminal windows)**.
3. Open Google Chrome or Microsoft Edge and navigate to: **`https://stld.pphlx/`**.

#### ⚡ 1-Line PowerShell Install
```powershell
irm https://raw.githubusercontent.com/pphlx/sTLD-Anycast/main/install.ps1 | iex
```

---

### 🍎 macOS (Recommended: 1-Click Universal `.pkg` Installer)
1. Download **[`sTLD-Anycast-Setup.pkg`](https://github.com/pphlx/sTLD-Anycast/releases/latest/download/sTLD-Anycast-Setup.pkg)** (Universal Binary: Apple Silicon M1–M4 + Intel).
2. Double-click to open the native macOS Installer wizard (if macOS Gatekeeper warns on first open, go to **System Settings → Privacy & Security → Open Anyway**). It automatically:
   * Installs **`sTLD Anycast.app`** in `/Applications` (Menu Bar companion) and universal `stld-anycast` in `/usr/local/bin`.
   * Pulls and trusts the live **ZeroTrustSSL Root CA (G2)** in macOS System Keychain (no separate `.crt` needed).
   * Enables macOS system Auto-Proxy PAC (`http://127.0.0.1:53535/proxy.pac`) so **Safari, Google Chrome, Edge, and curl** resolve sTLDs out of the box.
   * Registers the LaunchAgent and starts immediately in your Menu Bar.

---

### 🐧 Linux & CLI Install
```bash
curl -fsSL https://raw.githubusercontent.com/pphlx/sTLD-Anycast/main/install.sh | bash
```

---

## 3. Official Release Assets (v1.0.1)

| Platform | File | Size | SHA256 Checksum |
| :--- | :--- | :--- | :--- |
| **Windows Installer** | `sTLD-Anycast-Setup.exe` | 13.13 MB | `E28AE37953D9EC475A65F21378E65958CA4CBE80B601AED08CADFB18741BA23A` |
| **macOS Universal Installer** | `sTLD-Anycast-Setup.pkg` | CI-built Universal (`arm64`+`amd64`) | Published in `SHA256SUMS.txt` |
| **Windows Portable** | `sTLD-Anycast-v1.0.1-windows-amd64.zip` | 3.08 MB | `96ABB4B7B3563FB5BEF34C0B39CB52E8E5E8552ACACFAFA6C34E92DCE0E919A5` |
| **Linux x64** | `sTLD-Anycast-v1.0.1-linux-amd64.tar.gz` | 2.89 MB | `776A6C75196C22ACD44DB2366655B01AE66E6F7F62E6EC1DD4D498F74F0BE08F` |
| **macOS ARM64 CLI** | `sTLD-Anycast-v1.0.1-darwin-arm64.tar.gz` | 2.70 MB | `6A4E051D6A84D667C07EE95D356BF38C51B5D86624294A73465CED732C1AAC67` |
| **macOS Intel CLI** | `sTLD-Anycast-v1.0.1-darwin-amd64.tar.gz` | 2.94 MB | `3EF16B8DAB8CBC41E7F7CA69D4831914FAE01448525895FA7E360110EAA8165F` |

---

## 4. CLI Diagnostics & Management

```bash
# Check if the daemon is currently running
stld-anycast status

# Run directly in foreground (debugging)
stld-anycast run

# Cleanly uninstall background service
stld-anycast uninstall
```

---

## 5. Chrome Extension Integration

Install the **[sTLD Anycast](https://chromewebstore.google.com/detail/stld-anycast-%E2%80%94-sovereign/pmahioaondgdgcbmnlfhmcjpkienbhmc)** companion extension from the Chrome Web Store ([source & ZIP releases](https://github.com/pphlx/sTLD-Chrome)) for Yandex Browser, address-bar search redirects, and live telemetry:
* Routes any sovereign domain automatically to `127.0.0.1:53535`.
* Real-time routing telemetry, Direct Origin IP inspection, and ZeroTrustSSL Dual-Signature verification status.

---

## 6. License & Security

* **Distribution License**: Apache 2.0.
* **Integrity Guarantee**: All binaries in this release repository carry GitHub SLSA build provenance + `SHA256SUMS.txt` verification and enforce **ZeroTrustSSL Root CA (G2)** Dual-Signature + RFC 9460 `key65280` authority invariants.


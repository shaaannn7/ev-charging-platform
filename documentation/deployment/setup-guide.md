# Local Development Setup Guide — `[BRAND_NAME]`

> **Target host audited:** Kali GNU/Linux Rolling 2026.4 (`x86_64`), 8 vCPUs, 7.4 GiB RAM, 66 GiB free disk (audited 2026-12-25).  
> **Non-destructive note:** None of the installation commands below were executed during Phase 0. Run them only when you are ready to unblock Phases 3 and 5.

## Table of Contents
1. [Prerequisites & Audit Status](#1-prerequisites--audit-status)
2. [Enable `pnpm` via Corepack (Unblocks `BLK-001` / Phase 3)](#2-enable-pnpm-via-corepack-unblocks-blk-001--phase-3)
3. [Install Flutter Stable SDK (Unblocks `BLK-002` / Phase 5)](#3-install-flutter-stable-sdk-unblocks-blk-002--phase-5)
4. [Configure JDK 21 & User Android SDK (Unblocks `BLK-003` / Phase 5)](#4-configure-jdk-21--user-android-sdk-unblocks-blk-003--phase-5)
5. [Android Testing Target: Physical Device vs Emulator (`BLK-004` / `BLK-005`)](#5-android-testing-target-physical-device-vs-emulator-blk-004--blk-005)
6. [Docker & Non-Conflicting Host Ports (`BLK-006`)](#6-docker--non-conflicting-host-ports-blk-006)
7. [Node.js LTS Alignment (`BLK-010`)](#7-nodejs-lts-alignment-blk-010)
8. [Verification Checklist](#8-verification-checklist)
9. [Troubleshooting](#9-troubleshooting)

---

## 1. Prerequisites & Audit Status

| Tool | Current State | Needed By | Reference |
|---|---|---|---|
| Git | `2.53.0` (OK) | Phase 0+ | Already configured |
| Docker + Compose v5 | `28.5.2` / `v5.5.0` (OK, watch ports) | Phase 3+ | [§6](#6-docker--non-conflicting-host-ports-blk-006) |
| Node.js | nvm `v24.22.3` (OK, Maintenance LTS) | Phase 3+ | [§7](#7-nodejs-lts-alignment-blk-010) |
| `pnpm` | **MISSING** | Phase 3+ | [§2](#2-enable-pnpm-via-corepack-unblocks-blk-001--phase-3) |
| Flutter & Dart | **MISSING** | Phase 5+ | [§3](#3-install-flutter-stable-sdk-unblocks-blk-002--phase-5) |
| JDK 21 + `JAVA_HOME` | Installed at `/usr/lib/jvm/java-21-openjdk-amd64`; env unset | Phase 5+ | [§4](#4-configure-jdk-21--user-android-sdk-unblocks-blk-003--phase-5) |
| Android SDK + `ANDROID_HOME` | Present at `~/.android/sdk`; env unset; `/usr/bin/adb` shadows `PATH` | Phase 5+ | [§4](#4-configure-jdk-21--user-android-sdk-unblocks-blk-003--phase-5) |
| Android Emulator / AVD | **MISSING** (`/dev/kvm` available) | Phase 5+ (optional) | [§5](#5-android-testing-target-physical-device-vs-emulator-blk-004--blk-005) |

---

## 2. Enable `pnpm` via Corepack (Unblocks `BLK-001` / Phase 3)

Node `v24.22.3` already bundles Corepack `0.36.0`. Following official pnpm/Corepack guidance (`https://pnpm.io/installation`):

```bash
# Ensure you are using nvm Node 24
node -v   # expects v24.22.3

# Optional: refresh Corepack signatures if prepare fails
npm install --global corepack@latest

# Enable Corepack shim specifically for pnpm and activate latest stable
corepack enable pnpm
corepack prepare pnpm@latest --activate

# Verify
pnpm --version
```

*Why Corepack:* Lets the monorepo pin an exact `packageManager` field in root `package.json` starting in Phase 3 so CI and local installs stay reproducible.

---

## 3. Install Flutter Stable SDK (Unblocks `BLK-002` / Phase 5)

Verify required Linux packages and install Flutter stable per official docs (`https://docs.flutter.dev/get-started/install/linux`):

```bash
# Linux build dependencies (Debian/Kali)
sudo apt update
sudo apt install -y curl unzip git xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev

# Clone Flutter stable into ~/development
mkdir -p "$HOME/development"
git clone https://github.com/flutter/flutter.git -b stable "$HOME/development/flutter"
```

Add Flutter to your shell profile (`~/.zshrc` or `~/.bashrc` — your account has both; check `echo $SHELL`):

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
```

Reload your shell and verify:

```bash
source ~/.zshrc   # or ~/.bashrc
flutter --version
dart --version
```

---

## 4. Configure JDK 21 & User Android SDK (Unblocks `BLK-003` / Phase 5)

Your machine already has **OpenJDK 21** (`/usr/lib/jvm/java-21-openjdk-amd64`) and a newer user-owned Android SDK (`/home/shan/.android/sdk`) with `cmdline-tools;19.0`, `platform-tools 37.0.1`, `build-tools 35.0.0 & 36.0.0`, `platforms android-36 & android-37.0`, `ndk 27.0.12077973`, `cmake 3.22.1`, and accepted licenses.

Because Debian's older `/usr/lib/android-sdk/platform-tools/adb` (`34.0.5-debian`) currently comes earlier in `PATH`, **prepend** your user SDK directories before `/usr/bin` in `~/.zshrc` (or `~/.bashrc`):

```bash
# Java 21 (avoid OpenJDK 25 default for Flutter/AGP compatibility)
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64

# User-owned Android SDK (do NOT use /usr/lib/android-sdk)
export ANDROID_HOME="$HOME/.android/sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"

# Prepend so newer platform-tools/adb (37.0.1) wins over /usr/bin/adb (34.0.5)
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
```

Reload your shell and point Flutter explicitly at JDK 21 and `~/.android/sdk` (per `https://docs.flutter.dev/platform-integration/android/setup`):

```bash
flutter config --jdk-dir="$JAVA_HOME"
flutter config --android-sdk="$ANDROID_HOME"
flutter doctor --android-licenses
flutter doctor -v
```

*(Note: verify `which adb` returns `/home/shan/.android/sdk/platform-tools/adb` and `java -version` shows `21.x`.)*

---

## 5. Android Testing Target: Physical Device vs Emulator (`BLK-004` / `BLK-005`)

**Recommended on this 7.4 GiB RAM laptop:** Use a **physical Android device** over USB/ADB (mirrors the `SPEC.md` §8 target of 4–6 GB RAM phones and avoids ~2–3 GiB emulator overhead):
1. Enable **Developer Options → USB Debugging** on the Android device.
2. Connect via USB and accept the RSA prompt.
3. Run `adb devices` and `flutter devices`.

**Optional emulator setup** (`/dev/kvm` is present and `shan` is already in the `kvm` group):
```bash
# Check available packages first (do not blindly install unverified API levels)
sdkmanager --list | grep -E "emulator|system-images;android-(35|36)"

# Example (verify image name from --list output above)
sdkmanager "emulator" "system-images;android-36;google_apis;x86_64"

# Create a modest-RAM AVD (1536–2048 MB) suited to a 7.4 GiB host
avdmanager create avd -n ev_pixel_api36 -k "system-images;android-36;google_apis;x86_64" --device "pixel_6"
```
Tip: Pause unrelated Docker stacks before launching the emulator to avoid heavy swapping.

---

## 6. Docker & Non-Conflicting Host Ports (`BLK-006`)

During the Phase 0 audit, 12 running Docker containers occupied:
`3001`, `5173`, `5432`, `5433`, `6379`, `6380`, `6381`, `8000`, `9000`, `9001`, `20128–20129`, `20132`.

Phase 3's `infra/docker/docker-compose.yml` will use **separate configurable host ports** (defaulting to PostGIS `5442`, Redis `6389`, S3 API/Console `9010`/`9011`, API `4000`, Admin `3000`, OCPI mock `4010`). Do **not** stop or remove unrelated containers.

Verify port availability before starting Phase 3 services:
```bash
ss -tlnp | grep -E ':(3000|4000|4010|5442|6389|9010|9011)\b' || echo "All proposed ports are free"
```

---

## 7. Node.js LTS Alignment (`BLK-010`)

Per the official Node.js release schedule (`https://github.com/nodejs/release`, checked Dec 2026):
- **Node 24 (`Krypton`)** — Maintenance LTS (EOL **2028-04-30**) — currently active via nvm (`v24.22.3`).
- **Node 26 (`Lithium`)** — Active LTS (EOL **2029-04-30**).

Before Phase 3, decide whether to pin `.nvmrc` to `24` (zero install needed) or install `nvm install 26` for Active LTS.

---

## 8. Verification Checklist

Run after completing §§2–5:
```bash
git --version
node -v
pnpm --version
docker --version && docker compose version
java -version          # expect 21.x
which adb && adb version # expect ~/.android/sdk/platform-tools/adb (37.x)
flutter doctor -v      # expect Android toolchain OK
```

---

## 9. Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| `Unsupported class file major version 69` | Gradle invoked OpenJDK 25 instead of 21 | Check `echo $JAVA_HOME` and `flutter config --jdk-dir="$JAVA_HOME"` |
| `adb` version conflicts / server killed loop | `/usr/bin/adb` (`34.0.5`) vs `~/.android/sdk/platform-tools/adb` (`37.0.1`) | Ensure `$ANDROID_HOME/platform-tools` precedes `/usr/bin` in `PATH` |
| `port is already allocated` in Phase 3 | Collision with existing Docker containers | Override `POSTGRES_HOST_PORT`, `REDIS_HOST_PORT`, etc. in local `.env` |
| Laptop freezes / heavy swap during Gradle/emulator | 7.4 GiB RAM exhausted by 12 running containers + Gradle + AVD | Use physical Android device; stop unnecessary background apps/containers; avoid parallel builds |
| `corepack prepare` signature error | Older bundled Corepack key | Run `npm install --global corepack@latest` and retry |

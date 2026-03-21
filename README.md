# Install Flox on Fresh Ubuntu

[Flox](https://flox.dev) is a developer environment manager built on Nix. It is **not** available in the standard Ubuntu apt repositories. This repo provides an installation script for fresh Ubuntu systems.

## Requirements

- Ubuntu 20.04, 22.04, or 24.04 (any Debian-based distro)
- Architecture: `x86_64` (Intel/AMD 64-bit) or `aarch64` (ARM 64-bit)
- Root / sudo access
- Internet connection

## Quick Start

### With curl

```bash
curl -fsSL https://raw.githubusercontent.com/arsen3d/flox/refs/heads/main/install.sh | sudo bash
```

### With wget

```bash
wget -qO- https://raw.githubusercontent.com/arsen3d/flox/refs/heads/main/install.sh | sudo bash
```

### Download first, then run

```bash
curl -fsSL https://raw.githubusercontent.com/arsen3d/flox/refs/heads/main/install.sh -o install.sh
sudo bash install.sh
```

The script will:

1. Detect your CPU architecture (`x86_64` or `aarch64`)
2. Install `wget` via `apt-get` if missing
3. Fetch the latest Flox version from the GitHub releases API (falls back to `1.10.0`)
4. Download the official `.deb` package from `downloads.flox.dev`
5. Install it with `apt install` (resolves dependencies automatically)
6. Register the Flox apt repository so future upgrades work with `apt upgrade`

## Manual Installation (step-by-step)

If you prefer to run the steps yourself:

### 1. Install wget or curl

**wget:**
```bash
sudo apt-get update
sudo apt-get install -y wget
```

**curl:**
```bash
sudo apt-get update
sudo apt-get install -y curl
```

### 2. Download the .deb package

Replace `<VERSION>` with the latest release (check [github.com/flox/flox/releases](https://github.com/flox/flox/releases)).

**x86_64 (Intel/AMD) — wget:**
```bash
wget -O /tmp/flox.deb \
  https://downloads.flox.dev/by-env/stable/deb/flox-<VERSION>.x86_64-linux.deb
```

**x86_64 (Intel/AMD) — curl:**
```bash
curl -fsSL -o /tmp/flox.deb \
  https://downloads.flox.dev/by-env/stable/deb/flox-<VERSION>.x86_64-linux.deb
```

**aarch64 (ARM) — wget:**
```bash
wget -O /tmp/flox.deb \
  https://downloads.flox.dev/by-env/stable/deb/flox-<VERSION>.aarch64-linux.deb
```

**aarch64 (ARM) — curl:**
```bash
curl -fsSL -o /tmp/flox.deb \
  https://downloads.flox.dev/by-env/stable/deb/flox-<VERSION>.aarch64-linux.deb
```

### 3. Install the package

```bash
sudo apt install /tmp/flox.deb
```

Using `apt install` (not `dpkg -i`) ensures dependencies are resolved and the Flox apt repository is registered in `/etc/apt/sources.list.d/` for future upgrades.

### 4. Verify

```bash
flox --version
```

## Upgrading Flox

Once installed, Flox registers its own apt source. Upgrade it like any other apt package:

```bash
sudo apt update
sudo apt upgrade flox
```

## Getting Started with Flox

```bash
flox init          # create a new environment in the current directory
flox search hello  # search nixpkgs (80,000+ packages)
flox install hello # install a package into the environment
flox activate      # enter the environment (adds packages to PATH)
```

## Troubleshooting

| Symptom | Fix |
|---|---|
| `wget: command not found` | Run `sudo apt-get install -y wget` first |
| `curl: command not found` | Run `sudo apt-get install -y curl` first |
| `404 Not Found` on download | Check the [releases page](https://github.com/flox/flox/releases) for the current version and update the URL |
| `flox: command not found` after install | Log out and back in, or run `source /etc/profile` |
| Nix daemon errors | Run `sudo systemctl status nix-daemon` and `sudo systemctl restart nix-daemon` |

## How it works

Flox is distributed as a `.deb` package hosted at `downloads.flox.dev`. The package bundles Nix and configures it automatically. After installation it registers `https://downloads.flox.dev/by-env/stable/deb/` as an apt source, so subsequent `apt upgrade` commands keep Flox up to date without any manual intervention.

## References

- [Flox official install docs](https://flox.dev/docs/install-flox/install/)
- [Flox GitHub releases](https://github.com/flox/flox/releases)
- [Flox documentation](https://flox.dev/docs/)

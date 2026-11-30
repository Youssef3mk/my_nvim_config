# Consolidated Neovim Dependencies Installation Commands for Fedora

## Overview

* **LSP:** Lua, Rust, C, C++, C#
* **Debug:** C, C++, Rust, C#
* **Formatter:** Lua, Rust, C, C++, C#
* **Themes Layer:** `/home/youssef/.config/nvim/lua/theme_switcher.lua` — install external themes in `basic.lua` and configure them in `theme_switcher.lua`
* **Search:** Telescope (`ripgrep`, `fd-find`)

---

## 1. Install Core Packages via Fedora Repositories (DNF)

Includes C/C++ (`gcc`, `g++`, `clangd`, `gdb`), Rust, .NET, search tools (`ripgrep`, `fd`), and build/archive utilities (`git`, `curl`, `tar`, `unzip`, `cmake`, `make`).

```bash
sudo dnf install -y \
  git curl tar unzip cmake make \
  gcc gcc-c++ clang clang-tools-extra gdb \
  rust cargo rust-analyzer rust-src \
  dotnet-sdk-10.0 \
  ripgrep fd-find \
  libunwind-devel
```

> **Note:** If `dotnet-sdk-10.0` is unavailable on your Fedora release, use:
> ```bash
> sudo dnf install -y dotnet-sdk-9.0  # or dotnet-sdk-8.0
> ```

---

## 2. Install Roslyn Language Server (C# LSP)

Installed globally via `dotnet tool`:

```bash
dotnet tool install --global roslyn-language-server
```

To update later:

```bash
dotnet tool update --global roslyn-language-server
```

---

## 3. Install `netcoredbg` Debugger & Lua Tooling

### `netcoredbg` (from GitHub Releases)

Download the prebuilt release from Samsung's official GitHub repository and link it to `/usr/local/bin`:

```bash
mkdir -p /tmp/netcoredbg-install && cd /tmp/netcoredbg-install
curl -L -o netcoredbg.tar.gz "https://github.com/Samsung/netcoredbg/releases/latest/download/netcoredbg-linux-amd64.tar.gz"
tar -xzf netcoredbg.tar.gz
sudo rm -rf /usr/local/netcoredbg
sudo mv netcoredbg /usr/local/netcoredbg
sudo ln -sf /usr/local/netcoredbg/netcoredbg /usr/local/bin/netcoredbg
cd ~ && rm -rf /tmp/netcoredbg-install
```

> **Note:** If your machine uses ARM64, replace `linux-amd64` with `linux-arm64` in the download URL above.

### Lua Formatter & LSP

Install `stylua` via Cargo:

```bash
cargo install stylua
```

Install the Lua language server inside Neovim via Mason:

```vim
:MasonInstall lua-language-server
```

---

## 4. Install Ghostty Terminal (via Fedora COPR)

Enable the COPR repository and install `ghostty`:

```bash
sudo dnf copr enable scottames/ghostty
sudo dnf install -y ghostty
```

### Ghostty Keybind Workaround

Add the following lines to your Ghostty configuration file so these bindings pass through as expected:

```ini
keybind = ctrl+shift+arrow_up=unbind
keybind = ctrl+shift+arrow_down=unbind
```

---

## 5. Add .NET Tools Directory to `PATH`

Run once so the shell can locate global `dotnet` tools:

```bash
echo 'export PATH="$PATH:$HOME/.dotnet/tools"' >> ~/.bashrc
source ~/.bashrc
```
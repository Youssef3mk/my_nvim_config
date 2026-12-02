# Consolidated Neovim Dependencies Installation Commands for Fedora

## Overview

* **LSP:** Lua, Rust, C, C++, C#
* **Debug:** C, C++, Rust, C#
* **Formatter:** Lua, Rust, C, C++, C#
* **Themes Layer:** `~/.config/nvim/lua/theme_switcher.lua` — install external themes in `lua/plugin/basic.lua` and configure them in `lua/theme_switcher.lua`
* **Search:** Telescope (`ripgrep`, `fd-find`)

--- 

## Configuration Catalog

### 1. Directory & File Structure

* `init.lua`: Leader keys (`<Space>`), general editor options, Normal/Visual/Insert keymaps, undo/redo (`<C-z>` / `<C-y>`), auto-save toggle (`<leader>as`), `LspAttach` keymaps, and bootstrap/setup for `lazy.nvim` and `theme_switcher`.
* `lua/plugin/basic.lua`: Plugin declarations and configurations managed by `lazy.nvim` (`onedark.nvim`, `cyberdream.nvim`, `mason.nvim`, `conform.nvim`, `nvim-lspconfig`, `roslyn.nvim`, `nvim-dap` + `nvim-dap-ui` + `nvim-nio`, `telescope.nvim`, `neo-tree.nvim`, `blink.cmp`, `nvim-treesitter`, `code_runner.nvim`, `competitest.nvim`).
* `lua/theme_switcher.lua`: Custom module providing `:ThemeNext`, `:ThemeSelect`, `<leader>tt`, and `<leader>tT` to cycle or select between configured colorscheme modes.
* `~/.config/clangd/config.yaml`: Auto-generated on first `nvim-lspconfig` setup if missing, adding `-std=c++23`, `-Wall`, and `-Wextra` for `clangd`.
* `~/.config/nvim/templates/cp.cpp`: Template path referenced by `competitest.nvim` for C++ problems.
* `~/.config/ghostty/config.ghostty`: Terminal configuration file for Ghostty keybindings and appearance.

### 2. Core Keymaps Summary  (it always edit check filles   it alot and it can conflict if you not prepare it good   )
if you notice any action is take along or stuck it is almostly  beacause you have same start of keybind ex 
* leader +e+t 

* leader +e   (here neovim will wait some time to check if you enter t or not )

* because that key bind should be carefully when you edit it  current keybinds may be messy i know  
---

## etc

1. **Hardcoded Paths & Environment Assumptions:**
   * In `lua/plugin/basic.lua`, `roslyn` expects `~/.dotnet/tools/roslyn-language-server` (installed globally via `dotnet tool install --global roslyn-language-server` and added to `PATH`).
   * In `lua/plugin/basic.lua`, `competitest.nvim` points `template_file.cpp` to `~/.config/nvim/templates/cp.cpp` — create this template file or update the path if you do not use a custom C++ competitive template.
   * In `init.lua`, `TERMINAL` and `terminal_emulator` are set to `"ghostty"`; change this if you use a different terminal emulator.
2. **System & External Tools Required by Config:**
   * **Formatters (`conform.nvim`):** `stylua` (Lua), `clang-format` / `clang-tools-extra` (C/C++), `rustfmt` (Rust), and `csharpier` (C#, if used) must be installed in `PATH` or via Mason/dotnet tools.
   * **Debuggers (`nvim-dap`):** `gdb` (C/C++/Rust) and `netcoredbg` (C#) must be available in `PATH`.
   * **Telescope (`live_grep` / `find_files`):** `ripgrep` (`rg`) and `fd-find` (`fd`) improve search performance and reliability.
   * **Keybind Conflicts:** `<C-S-...>` and `<A-...>` shortcuts depend on your desktop environment and terminal emulator (`Ghostty`) passing them through without intercepting them.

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

> **Note:** If `dotnet-sdk-10.0` is unavailable on your Fedora old  release, use:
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

The Neovim config stops the Roslyn client  and Microsoft.CodeAnalysis.LanguageServer  process after neovim exit  (this fix ,other lsp not face this problem )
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
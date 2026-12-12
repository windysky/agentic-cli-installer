# Agentic CLI Installer v1.19.0

**Last Modified:** December 11, 2026

An interactive installer that manages multiple AI coding CLI tools from one place. It detects installed versions, fetches latest versions, and lets you install, update, or remove tools in a single run.

## Quick Start

### Prerequisites

- `curl` (required for all installation methods)
- Linux/WSL: `~/.local/bin/node` and `~/.local/bin/npm` pointing at an nvm-managed Node.js LTS (>= 22.9.0). A conda environment is **not** required for npm tools.
- `bunx` or `npx` for oh-my-opencode addon (comes with Node/npm)

Note (Linux/WSL): every npm operation, including npm self-updates, uses `~/.local/bin/npm` run by the node `~/.local/bin/node` points to, whichever conda environment is active (base included). There is no conda or system npm fallback. One-time setup:

```bash
export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"
nvm install --lts && nvm alias default 'lts/*'
NEW=$(nvm version 'lts/*')
ln -sfn "$NVM_DIR/versions/node/$NEW/bin/node" ~/.local/bin/node
ln -sfn "$NVM_DIR/versions/node/$NEW/bin/npm"  ~/.local/bin/npm
```

**Moving an existing machine to this layout:** `migrate_npm_to_nvm.sh` does the whole move in one run. It installs the latest Node LTS with nvm (carrying the old version's global packages over), re-points `~/.local/bin/{node,npm}`, updates npm, runs `setup.sh --force`, makes sure each managed npm tool has a working nvm copy, offers to remove the leftover conda copies (one `[y/N]` for all, default No), and prints which `codex`/`npm` each kind of shell resolves. Run it in a plain terminal (it asks questions), after `git pull --ff-only`; `--dry-run` shows every change without making it. It is safe to re-run.

```bash
cd <this repo> && git pull --ff-only && ./migrate_npm_to_nvm.sh --dry-run   # preview
./migrate_npm_to_nvm.sh                                                     # apply
```

Windows (`install_coding_tools.bat`) is also conda-free: it runs from PowerShell 5.1 or CMD, resolves Node/npm from user/system installs while ignoring conda paths, and auto-installs/upgrades Node.js LTS (as well as `jq` and `gh`) via `winget` when needed. No uv-managed tools are included.

### Installation

**Option 1: Using the deployment script (recommended)**

```bash
# Clone the repository
git clone https://github.com/windysky/agentic-cli-installer.git
cd agentic-cli-installer

# Run the deployment script
chmod +x setup.sh
./setup.sh --configure-path
```

**Option 2: Manual installation**

```bash
# Clone the repository
git clone https://github.com/windysky/agentic-cli-installer.git
cd agentic-cli-installer

# Make the script executable
chmod +x install_coding_tools.sh

# Run the installer (interactive mode)
./install_coding_tools.sh

# Or run in non-interactive mode (auto-proceed with defaults)
./install_coding_tools.sh --yes
```

**Windows:**

```powershell
# Clone the repository
git clone https://github.com/windysky/agentic-cli-installer.git
cd agentic-cli-installer

# Run the batch script
.\install_coding_tools.bat

# Or run in non-interactive mode
.\install_coding_tools.bat --yes
```

Note: Run the Windows installer from PowerShell 5.1 or CMD — conda is no longer required. Node/npm are resolved from user/system installs (ignoring conda paths), and Node.js LTS, `jq`, and `gh` are installed via `winget` when needed.

## Features

- **Interactive TUI** with per-tool actions (install, update, remove, skip)
- **Multi-format version detection** for npm, uv, and native tools
- **Latest version fetching** from npm, PyPI, and GitHub releases
- **Cross-platform support** for macOS/Linux (`.sh`) and Windows (`.bat`)
- **Cross-platform deployment script** for easy installation
- **Non-interactive mode** with `--yes`/`-y` flag for automation
- **Auto-install script** for processing multiple conda environments
- **Conda-free Node/npm** on Linux/WSL (nvm) and Windows (user/system Node/npm, auto-installed via `winget`)
- **Installer integrity checks** using SHA-256 verification before running remote installers
- **Managed uninstall safety** for MoAI-ADK using installer-owned path markers

## Supported Tools

| Tool | Package | Manager | Installation Method |
|------|---------|----------|-------------------|
| [MoAI Agent Development Kit](https://github.com/modu-ai/moai-adk) | `moai-adk` | native | `curl -fsSL https://raw.githubusercontent.com/modu-ai/moai-adk/main/install.sh | bash` |
| [Claude Code CLI](https://github.com/anthropics/claude-code) | `claude-code` | native | [Official installer](https://claude.ai/install.sh) |
| [OpenAI Codex CLI](https://github.com/openai/codex) | `@openai/codex` | npm | `npm install -g @openai/codex` |
| [Antigravity CLI](https://github.com/google-antigravity/antigravity-cli) | `antigravity` | native | `curl -fsSL https://antigravity.google/cli/install.sh | bash` |
| [OpenCode CLI](https://github.com/opencode-ai/opencode) | `@opencode/cli` | npm | `npm install -g @opencode/cli` |
| [OmO](https://github.com/code-yeongyu/oh-my-openagent) | `omo-ai` | npm | `npm install -g omo-ai` |

Note: on Linux/WSL, npm installs run through the nvm npm at `~/.local/bin/npm`. After an npm tool is installed or updated, leftover copies of it inside conda environments are listed and can be removed on request (asks `[y/N]`, defaults to No). On Windows, npm installs use a non-conda user/system Node/npm (auto-installed/upgraded via `winget` when missing or below the minimum, ignoring conda paths). No uv-managed tools are included.

## Usage

### Interactive Mode

```bash
install_coding_tools.sh
```

This displays an interactive menu where you can:
- Toggle tool selection by pressing numbers (skip → install → remove)
- Press Enter to proceed with selected actions
- Press Q to quit

### Non-Interactive Mode

```bash
install_coding_tools.sh --yes
# or
install_coding_tools.sh -y
```

Automatically proceeds with default selections (tools with available updates).

### Auto-Install Across Environments

The `auto_install_coding_tools` script processes all conda environments:

```bash
auto_install_coding_tools
```

## Deployment Script

The `setup.sh` script provides automatic deployment:

```bash
./setup.sh                           # Interactive installation
./setup.sh --configure-path          # Install and configure PATH
./setup.sh --force                   # Skip confirmation prompts
./setup.sh --force --configure-path  # Non-interactive with PATH config
./setup.sh --help                    # Show help message
```

### Deployment Features

- **Automatic platform detection** - WSL, Linux, macOS
- **WSL dual-filesystem support** - Installs both Unix and Windows scripts
- **Backup of existing files** - Preserves your current installations
- **Executable permissions** - Automatically sets chmod +x
- **PATH configuration** - Optional helper to add `~/.local/bin` to your PATH

### Platform-Specific Behavior

**WSL (Windows Subsystem for Linux):**
- Installs `install_coding_tools.sh` to `~/.local/bin/`
- Installs `auto_install_coding_tools` to `~/.local/bin/`
- Installs `install_coding_tools.bat` to `/mnt/c/Users/<username>/.local/bin/`
- Installs `codex_wrapper.sh` as `~/.local/bin/codex`, only when `~/.local/bin/node` resolves to an executable node (otherwise skipped, existing `codex` left as is)
- Creates backups in `~/.local/bin.backup/`

**Linux/macOS:**
- Installs `install_coding_tools.sh` to `~/.local/bin/`
- Installs `auto_install_coding_tools` to `~/.local/bin/`
- Installs `codex_wrapper.sh` as `~/.local/bin/codex`, only when `~/.local/bin/node` resolves to an executable node
- Creates backups in `~/.local/bin.backup/`

**Windows:**
- Run `install_coding_tools.bat` directly (no deployment script needed)

## Notes

- On Linux/WSL, the script runs in any conda environment, `base` included, or with no conda at all. In `base` (or with no environment active), only the steps that would `conda install` into that environment (`gh` / `jq` for moai-adk) are skipped, with a warning. (Before v1.15.0 the script refused to run in `base`.) On Windows, `install_coding_tools.bat` requires no conda and installs `gh` and `jq` via `winget`.
- Version checks use network calls; slow or blocked connections may show `Unknown` for latest versions.
- The deployment script uses `~/.local/bin/` which follows the [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/basedir-spec-latest.html).

## Troubleshooting

### Command not found after installation

If you get `command not found: install_coding_tools.sh` after running the deployment script:

```bash
# Option 1: Re-run with PATH configuration
./setup.sh --configure-path

# Option 2: Manually add to PATH (add to your ~/.bashrc or ~/.zshrc)
export PATH="$HOME/.local/bin:$PATH"

# Option 3: Use the full path
~/.local/bin/install_coding_tools.sh
```

### Permission denied

If you get "Permission denied" when running the installer:

```bash
chmod +x ~/.local/bin/install_coding_tools.sh
chmod +x ~/.local/bin/auto_install_coding_tools
```

### Installation Summary

After successful installation, you should see output similar to:

```
=== Installation Summary ===

[SUCCESS] Deployment completed successfully!

Installed scripts:
  Unix:   ~/.local/bin/install_coding_tools.sh
  Auto:   ~/.local/bin/auto_install_coding_tools
  Codex:  ~/.local/bin/codex (only when the codex wrapper was deployed)
  Windows: /mnt/c/Users/username/.local/bin/install_coding_tools.bat (WSL only)

Backup location: ~/.local/bin.backup
```

## Change Log

### v1.19.0 - December 12, 2026

- **MoAI-ADK v4 install fixed**: the installers now fetch the v4 installer from `https://adk.mo.ai.kr/install.sh` (`install.ps1` on Windows); the old repository address returned 404. The menu shows `4.2650.0`, not `moai-adk-v4.2650.0`.
- **Nothing of v3 is deleted**: the upstream installer renames a v3 `moai` and moves the old `~/.moai` into a backup only when you say yes. A shadowing older `moai` is moved aside (`.v3-backup-<stamp>`), never removed. Run `moai update` once in each v3 project to move its `.moai/`.
- **v4 layout**: files live in `~/.moai/versions/<version>/`; the `moai` command is a link in `~/.local/bin`. Uninstall removes the link only.

### v1.18.0 - December 11, 2026

- **Windows installer is now conda-free**: `install_coding_tools.bat` runs directly from PowerShell 5.1 or CMD without requiring conda. Node/npm are resolved from user/system installs while ignoring conda paths.
- **Auto-install via `winget` with registry PATH refresh**: when Node.js is missing or older than the minimum (`22.9.0`), the Windows installer upgrades or installs Node.js LTS (`OpenJS.NodeJS.LTS`) via `winget`. `jq` (`jqlang.jq`) and `gh` (`GitHub.cli`) are now installed via `winget` instead of `conda-forge`, and `PATH` is refreshed from the Windows registry afterwards.
- **Windows fixes**: fixed PowerShell parameter binding and `npm.cmd` invocation. (Run once by the owner on a real Windows machine from PowerShell 5.1: menu, detection and a Codex install worked; the winget Node.js, jq and gh paths were not exercised.)

### v1.17.0 - December 6, 2026

- **New tool row: OmO**: the menu installs and updates the npm package `omo-ai`, which provides the `omo` command. OmO is a standalone coding agent, not an OpenCode plugin, and it requires Node >= 24. `omo setup --yes` imports an OpenCode configuration (providers, MCP servers, skills, default model) and is run by the user; the installer does not run it.
- **Telemetry is left to the user**: the installer changes no telemetry setting. OmO reports that it sends usage telemetry by default and that it can be turned off with `DO_NOT_TRACK=1` or `OMO_DISABLE_TELEMETRY=1`.
- **The oh-my-opencode addon row is removed**: under OpenCode 2.x the `oh-my-openagent` plugin registers but adds no agents or commands, and its own `uninstall` command no longer removes it (it cleans Codex state only), so the installer's remove action always failed. An existing install is removed by hand: drop its entry from the `plugin` array of `~/.config/opencode/opencode.json`, then run `~/.local/bin/npm uninstall -g oh-my-opencode`.

### v1.16.0 - December 6, 2026

- **OpenCode moves to `@opencode/cli`**: the menu installs and updates OpenCode 2.x (`@opencode/cli`) instead of 1.x (`opencode-ai`). Both ship the `opencode` bin, so npm refuses to install one next to the other. The installer removes the legacy `opencode-ai` package before the install and stops with an error if that removal fails; Windows does the same before every `@opencode/cli` install or update.
- **A broken npm tool is offered for an update**: an npm tool that is installed but does not run shows as `<version> (broken)` in the Linux/WSL menu and is selected for an update by default, which reinstalls it with its install script allowed. The Windows installer refuses oh-my-opencode unless `opencode --version` succeeds.

### v1.15.2 - December 5, 2026

- **Antigravity "upgrade" upgrades**: Google's `install.sh` never overwrites an existing `agy`, so the upgrade used to change nothing and still report success. An existing `agy` is now updated with its own `agy update`, and the version is read again afterwards (Linux/WSL).
- **Windows PowerShell lookups work again**: five `powershell` calls in `install_coding_tools.bat` never received their argument, which left the Claude Code Authenticode check and the oh-my-opencode lookups inert. With the repaired call a real `claude.exe` reads as `Valid`.
- **A broken tool is not a success**: after an npm tool is installed or updated, its command is run once with `--version`; a command that fails is reported as a failure with the tool's own output. The oh-my-opencode addon is refused when `opencode --version` fails.

### v1.15.1 - December 5, 2026

- **npm installs run the package's install script again (npm 11.17+)**: npm 11.17 and newer skip a package's own install script during a global install unless the package is allow-listed, and still exit 0. The installer could therefore print `SUCCESS` while `opencode` was unusable, with `opencode --version` failing with "@opencode/cli's postinstall script was not run". Every npm install and update now passes `--allow-scripts=<package name>` in `install_coding_tools.sh` and `migrate_npm_to_nvm.sh`; `install_coding_tools.bat` passes it when the conda environment's npm is 11.17 or newer.
- **oh-my-opencode shows as installed**: the plugin registers itself under the name `oh-my-openagent`, which the installer did not recognize, so the addon always showed "Not Installed". Both names are now accepted, on Linux/WSL and on Windows.
- **oh-my-opencode installs again**: the addon's install command requires a `--gemini` value, which the installer had stopped passing in v1.12.0. A fresh install failed validation, and so did the reinstall step of an upgrade. The installer passes `--gemini=no` again.

### v1.15.0 - November 5, 2026

- **npm tools no longer depend on which conda environment is active (Linux/WSL)**: Codex, OpenCode, the npm row itself, and the npm-based helpers now all go through one npm, `~/.local/bin/npm`, run by the nvm Node that `~/.local/bin/node` points to. The installer, `codex update`, and a plain `npm install -g` therefore all update the same copy, whether you are in `base`, another environment, or none. If that npm is missing or mismatched, the installer says which check failed and prints the nvm setup commands. It never falls back to a conda or system npm.
- **`base` is allowed**: the installer no longer refuses to start in the base environment. In base it skips only the steps that would `conda install` into that environment (`gh` / `jq`).
- **Old conda copies are flagged**: after an npm tool is installed or updated, any copy of it still sitting inside a conda environment is listed with its version. You can then remove it with that environment's own npm (asks first, defaults to No, never in `--yes` mode).
- **`setup.sh` deploys a `codex` wrapper** to `~/.local/bin/codex` that always runs the nvm copy of Codex. It is deployed only when `~/.local/bin/node` is set up, so machines still on the conda layout keep their current `codex`.
- **Windows is unchanged**: `install_coding_tools.bat` still uses the active conda environment's npm.

### v1.14.6 - July 22, 2026

- **Installer flags an old moai that shadows the new one**: moai's installer places the latest version in a fixed location, but an older moai left on your PATH from a previous install location could keep winning, so `moai --version` still showed the old version and the installer warned "version did not change" even though the install succeeded. The installer now reports the newest moai it can find and, if an older copy is shadowing it on PATH, tells you exactly which file and offers to remove it (asks first, defaults to No, never in `--yes` mode, never your only copy).

### v1.14.5 - July 22, 2026

- **npm engine-aware selection now works on Windows conda**: v1.14.4's fix that avoids offering an npm your Node cannot run was silently inactive on Windows, because the installer looked for the conda `node.exe` only in `Scripts\` / `Library\bin\` — but on Windows conda it lives in the environment root. So a machine on a non-LTS Node (e.g. 24.10.0) was still offered `npm@12.0.1` and still hit `EBADENGINE`. The installer now finds the env-root `node.exe`, and the picker returns the newest compatible npm (11.18.0 for Node 24.10.0). WSL/Linux was already correct.

### v1.14.4 - July 20, 2026

- **npm upgrades respect `engines.node`**: on an environment with an odd-numbered (non-LTS) Node such as 25.x, the installer used to offer npm's newest release and then fail with `EBADENGINE`, because npm 12 supports only `^22.22.2 || ^24.15.0 || >=26.0.0`. It now offers the newest npm your conda environment's own Node can actually run, and installs exactly that pinned version rather than the `latest` tag — so the menu and the upgrade can no longer disagree. If the check cannot complete (offline, unreadable registry response, unrecognised version range), it falls back to the previous behaviour instead of blocking the upgrade.
- **Pre-release versions compare correctly**: an installed release candidate such as `3.0.0-rc12` was reported as up to date against a released `3.0.0`, because the suffix was discarded before comparison. Pre-releases now rank below their final release, and `rc9` / `rc10` / `rc12` sort in the order you would expect. Windows and Unix now share one comparator; previously Windows relied on a failed type conversion and could offer a downgrade as an "upgrade".

### v1.14.3 - July 12, 2026

- **Self-healing conda Node.js/npm**: environments where npm existed but could not run (outdated node), or where nodejs shipped without npm, previously forced a manual "update node, then install npm" fix. The installer now checks the conda env's own `node` binary (not the first one on PATH), retries failed conda nodejs solves through a ladder (`install "nodejs>=22.9.0"` → `update nodejs` → unpinned `install nodejs`), and — if npm is still missing or broken after Node.js is current — bootstraps npm from the official registry tarball using the env's node. Applies to both `install_coding_tools.sh` and `install_coding_tools.bat`.

### v1.14.2 - June 29, 2026

- **`setup.sh` now reports the deployed installer version**: the deployment summary prints the exact `install_coding_tools` version it just installed (e.g. `Installed installer version: v1.14.2`) and shows the version inline next to each deployed script, so you can confirm at a glance which version is now on your PATH.

### v1.14.1 - June 29, 2026

- **Antigravity latest-version detection**: the menu now shows and compares Antigravity CLI's latest version (previously always "Unknown"). The installer queries Antigravity's official release manifest — the same Cloud Run auto-updater endpoint its own installer uses — and reads the `version` field, in both `install_coding_tools.sh` and `install_coding_tools.bat`. Falls back to "Unknown" if the manifest can't be reached.

### v1.14.0 - June 29, 2026

- **Removed Google Jules CLI**: dropped `@google/jules` from the tool menu in both installers (per user request). Remaining tools renumber automatically (the `.bat` is index-driven).
- **Antigravity on Windows — remove path fixed**: uninstall now targets `%LOCALAPPDATA%\agy\bin\agy.exe` (where the Windows installer actually places `agy.exe`) instead of the Linux-style `~/.local/bin`, so "remove Antigravity" no longer silently no-ops on Windows. The Linux `.sh` path (`~/.local/bin/agy`) was already correct and is unchanged.
- **Antigravity on Windows — version detection**: when `agy` isn't yet on the active PATH (right after install, before a terminal restart), detection now falls back to `%LOCALAPPDATA%\agy\bin\agy.exe` so the installed version is recognized.
- **Claude Code upgrade (Windows)**: suppressed a cosmetic "The filename, directory name, or volume label syntax is incorrect" line that leaked from the npm-migration check during upgrades (the upgrade itself always succeeded).

### v1.13.1 - June 29, 2026

- **WSL → Windows account detection fix (`setup.sh`)**: on WSL hosts where Windows-interop is disabled, the deployer picked the wrong Windows account (`Administrator`, unwritable) for the `.bat` install target, failing with a permission error. Detection now skips built-in accounts and selects the writable, most-recently-used profile by `NTUSER.DAT` mtime; a `WIN_USER=<name>` override is available and the detected account is shown with a hint.

### v1.13.0 - June 29, 2026

- **Security (Windows)**: the insecure `curl -k` download fallback (Claude Code, MoAI-ADK, Antigravity) now requires explicit `y/N` consent and defaults to abort; the Claude Code Authenticode check now blocks and removes the binary on `HashMismatch` (tampering), while still warning-only on unsigned/untrusted so legitimate installs are not broken.
- **Windows "upgrade" action state**: an installed-but-outdated tool now shows a distinct "upgrade" action (cyan, `[U]`) instead of "install", matching the Unix 4-state cycle (skip → upgrade → remove → skip).
- **oh-my-opencode provider flags**: emit all nine documented provider flags, adding `--opencode-go`, `--kimi-for-coding`, `--vercel-ai-gateway` (all `=no`; verified against the official install guide).
- **Maintenance**: normalized `install_coding_tools.bat` to uniform CRLF line endings; documented `setup.bat`'s deploy divergence from `setup.sh` (and print the PATH directory); fixed the oh-my-opencode → opencode-ai auto-select on the upgrade path.

### v1.12.0 - June 27, 2026

- **Antigravity CLI added (replaces retired Gemini CLI)**: Google retired Gemini CLI; it is replaced by [Antigravity CLI](https://github.com/google-antigravity/antigravity-cli). Installed as a native binary via Google's official bootstrapper (`https://antigravity.google/cli/install.sh` on macOS/Linux, `install.cmd` on Windows), which writes the `agy` command to `~/.local/bin`, performs its own SHA-512 manifest verification of the downloaded binary, and self-updates in the background.
- **Gemini CLI removed**: Dropped `@google/gemini-cli` from both `install_coding_tools.sh` and `install_coding_tools.bat` (tool index 4), including its oh-my-opencode `--gemini` auto-detect **and** the static `--gemini=no` flag. The `--gemini=yes|no` flag is documented in oh-my-opencode's official install guide, but `--gemini=no` is the default — so omitting it is behaviorally safe, and with Gemini CLI retired `=no` is the desired value regardless. Removed to reduce noise.
- **Windows parity**: Antigravity's `install.cmd` runs through the same isolated child `cmd.exe` (`:run_cmd_script_isolated`) and `--ssl-no-revoke`/`-k` SSL fallback already used for Claude Code.

### v1.11.0 - April 23, 2026

- **Remove MoAI-ADK bootstrapper same-origin checksum warnings**: The `install.sh.sha256` / `install.ps1.sha256` files never existed in the upstream `modu-ai/moai-adk` repo, so the fetch always returned HTTP 404 and produced two spurious `[WARNING]` lines on every install. Even if the hash existed, fetching it from the same trust root as the payload added no security. Meaningful SHA-256 verification still happens downstream: the MoAI-ADK installer verifies the binary tarball against a hash committed to its release metadata. Bootstrapper integrity is enforced via TLS (`curl --proto '=https' --tlsv1.2`).

### v1.10.0 - March 22, 2026

- **Fix Claude Code CLI installation failure on Windows**: Run third-party batch installers (`install.cmd`) in an isolated child `cmd.exe` process to prevent them from terminating the parent installer session; fix npm global list check syntax

### v1.9.13 - March 14, 2026

- **Remove Claude checksum warnings**: Anthropic does not publish checksums for their installer; removed speculative fetch that always failed and produced two WARNING lines

### v1.9.12 - March 14, 2026

- **Fix clear screen crash**: `clear` command fails with "terminals database is inaccessible" on systems missing terminfo; falls back to ANSI escape sequence

### v1.9.11 - March 14, 2026

- **Auto PATH + aliases**: `setup.sh` now automatically adds `~/.local/bin` to PATH and configures CLI convenience aliases (`ccdd`, `claudeD`, `codexD`) in the shell config

### v1.9.10 - March 14, 2026

- **Fix tput crash**: Guard `tput` color initialization with `tput colors` probe so `setup.sh` doesn't abort on terminals with missing terminfo entries (e.g., fresh Ubuntu 24.04 with `TERM=xterm`)

### v1.9.9 - March 11, 2026

- **Fix conda detection**: Resolve conda command via `CONDA_EXE` and known installation paths when conda shell function is unavailable in non-interactive script context (fixes "conda not found" on fresh Ubuntu installs)

### v1.9.7 - March 8, 2026

- **Tool reorder**: Claude Code CLI now listed before MoAI-ADK (Claude Code is a prerequisite)
- **MoAI-ADK dependency check**: Installation now requires Claude Code CLI to be available; shows error if missing

### v1.9.6 - March 8, 2026

- **Fix action summary display**: Resolved `%%inst%%` for-variable collision causing "2nst" instead of version strings in Windows action summary
- **curl SSL fallback**: Added `--ssl-no-revoke` and `-k` fallback for Windows environments with certificate issues
- **Suppress npm check errors**: Fixed "filename, directory name, or volume label syntax is incorrect" during Claude Code installation

### v1.9.5 - March 8, 2026

- **Version display sync**: Banner versions in `.sh` and `.bat` now correctly show current version
- **Error handling fixes**: `remove_oh_my_opencode` calls now properly check return codes
- **Windows GitHub CLI**: Auto-installs `gh` via conda-forge when moai-adk is selected (parity with Unix)
- **CHANGELOG cleanup**: Merged duplicate entries, fixed version ordering
- **oh-my-opencode in README**: Added to Supported Tools table

### v1.9.4 - February 26, 2026

- **ast-grep auto-installation**: Automatically installs ast-grep via npm after MoAI-ADK installation for security scanning

### v1.9.3 - February 19, 2026

- **oh-my-opencode npm package update**: Added `npm install -g oh-my-opencode@latest` before plugin reinstall - addon type now properly updates the npm package
- **Required provider flags**: oh-my-opencode v3.7.4+ requires `--claude`, `--gemini`, `--copilot` flags - auto-detect now always includes these
- **Upstream bug workaround**: Handles inconsistent passThroughOptions error in oh-my-opencode v3.7.4

### v1.9.2 - February 19, 2026

- **oh-my-opencode installation bug fix**: Fixed return codes - installer now correctly reports failure when oh-my-opencode installation fails
- **Auto-detect providers**: Removed hardcoded `--XXX=no` flags - oh-my-opencode now auto-detects installed tools (OpenAI, zai-coding-plan, etc.)
- **Preserve config on update**: Existing `oh-my-opencode.json` configuration is preserved during reinstall
- **Interactive provider prompt**: New installations prompt for provider selection (Claude, OpenAI, Gemini, Copilot, OpenCode-Zen, ZAI)

### v1.9.1 - February 18, 2026

- **oh-my-opencode installed-version accuracy**: Installer now prefers the active conda environment's globally installed `oh-my-opencode` version before cache/plugin-spec fallbacks.

### v1.9.0 - February 18, 2026

- **oh-my-opencode version reporting fix**: Installed version now reflects OpenCode's cache state instead of mirroring npm "latest"
- **Legacy flag compatibility**: `install_coding_tools.sh` accepts `--skip-system-npm` (deprecated no-op)
- **setup.sh guard rails**: safer non-interactive prompts, shell config backup before PATH edits, and symlink/non-file overwrite protection

### v1.8.1 - February 15, 2026

- **jq auto-installation**: Automatically installs `jq` via conda when moai-adk is selected
- **Prevents settings.json corruption**: jq is required by moai-adk to safely edit JSON; without it, sed-based fallback corrupts pretty-printed files

### v1.8.0 - February 14, 2026

- **Windows oh-my-opencode detection fix**: Added fallback text search when PowerShell JSON parsing fails
- **Windows oh-my-opencode verification**: Added post-install verification to confirm plugin registration
- **Windows npm comparison fix**: Fixed delayed expansion in version comparison
- **Windows cache invalidation**: Invalidate npm cache after package removal

### v1.7.21 - February 14, 2026

- **GitHub CLI auto-installation**: Automatically installs `gh` via conda-forge when moai-adk is selected
- **Authentication reminder**: Shows `gh auth login` reminder after moai-adk installation

### v1.7.20 - February 14, 2026

- **Line ending fix**: Normalized `install_coding_tools.bat` to consistent CRLF format (prevents mixed line ending issues)

### v1.7.19 - February 11, 2026

- **Windows tool index fix**: Replaced hardcoded shift index with dynamic `TOOLS_COUNT` in batch initialization, preventing index drift when tool lists change.
- **Release consistency update**: Version strings and release notes aligned across scripts and docs.
- **Documentation cleanup**: Removed stale installer references after tool list updates.

### v1.7.18 - February 9, 2026

- **Node floor enforcement**: Conda installs/updates `nodejs>=22.9.0` when npm tools are selected; npm self-update remains via `npm install -g npm@latest` inside the env.
- **Removed system npm requirement**: Startup system-npm probe removed; only conda npm/Node is required.
- **MoAI installer alignment**: MoAI uses the native installer (no uv); pip-installed moai-adk is removed before install/update.
- **Removed mistral-vibe**: Tool list trimmed to currently supported tools; uv is no longer needed.

### v1.7.17 - February 8, 2026

- **Playwright MCP auto-installation**: Automatically installs and enables Playwright MCP server globally when Claude Code is installed or updated
- **Global MCP configuration**: Uses `claude mcp add --scope user` for project-independent Playwright MCP availability

### v1.7.16 - February 7, 2026

- **Playwright CLI auto-installation**: Automatically installs and updates `@playwright/cli` for Claude Code browser automation

### v1.7.15 - February 7, 2026

- **Seccomp filter auto-installation**: Automatically installs `@anthropic-ai/sandbox-runtime` for Claude Code sandbox security
- **Bubblewrap availability check**: Warns if bubblewrap is missing (optional, non-blocking)
- **Sandbox dependency orchestration**: New `setup_claude_sandbox()` function for coordinated dependency management

### v1.7.14 - February 7, 2026

- **log_warning() fix**: Now outputs to stderr instead of stdout, preventing warning capture by command substitution
- **MoAI-ADK update fix**: Resolved checksum mismatch issue caused by log_warning output being captured

### v1.7.13 - February 7, 2026

- **oh-my-opencode fix**: Version detection now checks `.plugin` (singular) instead of `.plugins` (plural) in opencode.json
- **oh-my-opencode install fix**: Checks if plugin is already registered before attempting installation (avoids upstream bug)

### v1.7.12 - February 7, 2026

- **oh-my-opencode version detection**: Fixed version detection via plugin registration in ~/.config/opencode/opencode.json

### v1.7.5 - February 7, 2026

- **Installer security hardening**: Claude installer is checksum-verified before execution; MoAI installer uses upstream `main` as requested.
- **MoAI uninstall safety**: Uninstall now removes only installer-managed MoAI binary paths and fails on partial/unsafe deletion attempts.
- **MoAI install verification**: Native MoAI install/update now verifies `moai` is available afterward and records owned install path.

### v1.7.4 - February 6, 2026

- **Windows npm policy**: System-level npm check removed; npm operations use conda npm only.
- **Conda npm updates**: npm updates run via `npm install -g npm@latest` within the active conda environment.
- **Batch parser fix**: Removed a cmd.exe parsing edge case that could stop prefetch on Windows.

### v1.7.1 - February 5, 2026

- **System npm optional-but-warned**: If system npm is missing or outdated and the user declines installation, the installer now warns and continues (Claude MCP features may not work). Added `--skip-system-npm` flag for automation.

### v1.7.0 - February 5, 2026

- **Dual npm handling**: System-level npm is still required for Claude MCP servers and is ensured up front; npm is also back in the menu (update-only) and conda-aware checks will install/update Node.js/npm inside the active environment when needed.
- **Menu restored**: npm (Node Package Manager) appears again in the tool list for visibility and updates.

### v1.6.0 - February 5, 2026

- **System npm required**: The shell installer checks for system-level npm (outside conda) at startup and auto-installs/updates it via `curl -q https://www.npmjs.com/install.sh | sudo bash` if missing or outdated.

### v1.5.1 - February 4, 2026

- **Fixed installer output**: Resolved a Bash `printf` error when printing bullet-style lines in the action summary/result sections

### v1.5.0 - February 4, 2026

- **MoAI-ADK Install**: Switched to `uv tool install moai-adk` to avoid upstream installer ANSI issues and improve portability
- **OpenCode Install**: Switched to npm-managed install (`npm install -g opencode-ai`) for consistent versioning and updates

### v1.4.0 - January 31, 2026

- **Non-Interactive Mode**: Added `--yes`/`-y` flag for automatic installation with default selections
- **Tool Management**: Added native installer support where appropriate (e.g., Claude Code)
- **Node.js/npm Requirements**: Now requires Node.js 22.9.0+ (includes npm 10+ for modern tool compatibility)
- **Fixed uv Updates**: uv tools now properly update to latest versions (removed `--force` for initial installs)
- **Version Verification**: Improved npm/Node.js version detection in conda environments

### v1.3.0 - January 28, 2026

- **Auto Install Script**: Added `auto_install_coding_tools` script that automatically processes all conda environments
- **Enhanced Deployment**: The `setup.sh` script now installs both `install_coding_tools.sh` and `auto_install_coding_tools`

### v1.2.0 - January 24, 2026

- Initial release with interactive TUI
- Support for 7 AI coding CLI tools
- Cross-platform support (macOS/Linux/Windows)

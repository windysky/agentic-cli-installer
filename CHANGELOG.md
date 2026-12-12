# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.19.0] - 2026-12-12

### Fixed

- **MoAI-ADK install and update failed with `curl: (22) ... 404`** (`install_coding_tools.sh`, `install_coding_tools.bat`): MoAI-ADK v4 (v4.2650.0, a Rust rewrite) removed `install.sh` / `install.ps1` from the repository's `main` branch. The installers now fetch `https://adk.mo.ai.kr/install.sh` and `https://adk.mo.ai.kr/install.ps1`.
- **Menu showed the latest MoAI-ADK as `moai-adk-v4.2650.0`** (both installers): release tags are now `moai-adk-v<version>`; the prefix is stripped.

### Changed

- **v4 layout** (`install_coding_tools.sh`): v4 installs to `~/.moai/versions/<version>/` and links `moai` into `~/.local/bin` (passed as `--install-dir`; the upstream installer never edits PATH). The ownership marker prefers that link, and uninstall removes only the link and says where the files remain.
- **No unattended v3 changes**: `--yes` is not forwarded to the upstream installer, so a v3 `moai` is renamed and the Go-era `~/.moai` is moved only when you answer yes at the upstream prompt.
- **Shadowed older `moai` is moved aside, not deleted** (both installers): the prompt renames the old binary to `moai.v3-backup-<stamp>` and prints the undo command.
- **Windows**: `%USERPROFILE%\.moai\path\moai.exe` is probed when `moai` is not on PATH, and a warning notes that upstream marks its Windows installer "not verified".

### Notes

- A v3 project needs `moai update` run once in its folder to move its `.moai/` (preview first; nothing is deleted). See upstream "Migrating from v3.x to v4.x".
- `jq` and GitHub CLI are still installed as MoAI-ADK dependencies; whether v4 still needs them was not verified.
- Verification: the Linux flow was exercised end to end in a scratch HOME (real v4.2650.0 download, link, version detection, shadow warning). The Windows changes were checked statically and one `for /f` fragment under cmd.exe; the Windows installer was not run.

## [1.18.0] - 2026-12-11

### Changed

- **Windows installer is now conda-free** (`install_coding_tools.bat`): runs directly from PowerShell 5.1 or CMD without requiring an Anaconda Prompt or an active conda environment.
- **Non-conda Node/npm resolution on Windows** (`install_coding_tools.bat`): resolves Node.js and npm from user/system installations while ignoring conda paths.
- **Auto-install/upgrade Node.js LTS via winget** (`install_coding_tools.bat`): when Node.js is missing or older than the minimum (`22.9.0`), the installer upgrades or installs `OpenJS.NodeJS.LTS` via `winget`.
- **`jq` and `gh` installed via winget** (`install_coding_tools.bat`): MoAI-ADK dependencies `jq` (`jqlang.jq`) and `gh` (`GitHub.cli`) are now installed via `winget` instead of `conda-forge`.
- **Registry PATH refresh after winget installs** (`install_coding_tools.bat`): reloads `PATH` from the Windows Machine and User registry keys after `winget` installs so newly installed tools are picked up in the same session.

### Fixed

- **PowerShell parameter binding and `npm.cmd` invocation** (`install_coding_tools.bat`): fixed PowerShell parameter binding issues and ensured npm is invoked reliably via `npm.cmd`.

### Unchanged

- **Linux/WSL & deployers**: `install_coding_tools.sh`, `setup.sh`, and `setup.bat` have no behavior changes (version sync only).

> **Verification note:** The owner ran this Windows flow from PowerShell 5.1 on a real Windows machine (menu, tool detection, a Codex install) and reported it working. The winget Node.js, `jq` and `gh` install paths were not exercised.

## [1.17.0] - 2026-12-06

### Added

- **OmO is a new npm-managed tool row** (`install_coding_tools.sh`, `install_coding_tools.bat`): the menu installs and updates the npm package `omo-ai`, which provides the `omo` command. OmO is a standalone coding agent, not an OpenCode plugin. It declares Node >= 24. The installer neither runs `omo setup` nor changes telemetry settings (OmO reports that it sends usage telemetry by default and can be turned off with `DO_NOT_TRACK=1` or `OMO_DISABLE_TELEMETRY=1`).

### Removed

- **The `OpenCode - oh-my-opencode` addon row** (`install_coding_tools.sh`, `install_coding_tools.bat`): under OpenCode 2.x the plugin registers but adds nothing, and its own `uninstall` command cleans Codex state only (it answers `error: unknown option '--no-tui'` to the command the installer ran), so the menu's remove action always failed. An existing install is removed by hand: drop its entry from the `plugin` array of `~/.config/opencode/opencode.json`, then run `~/.local/bin/npm uninstall -g oh-my-opencode`. The addon code stays in both files, unreferenced, for a later cleanup.

## [1.16.0] - 2026-12-06

### Changed

- **OpenCode moves to the 2.x npm package** (`install_coding_tools.sh`, `install_coding_tools.bat`, `migrate_npm_to_nvm.sh`): the menu installs and updates `@opencode/cli` instead of `opencode-ai` (1.x, last release 1.19.6). Both ship the `opencode` bin, so npm refuses to install one next to the other (`EEXIST: file already exists`). On Linux/WSL the installer removes the legacy `opencode-ai` package when npm lists it, before the install, on both the install and the update path, and stops with an error when that removal fails. The Windows `.bat` uninstalls the legacy package before every `@opencode/cli` install or update as well; for a package that is not installed that is a no-op (checked on npm 10.9, 11.6, 11.8, 11.20 and 12.2).

### Added

- **An installed-but-broken npm tool shows as broken and is repaired** (`install_coding_tools.sh`): a package that npm lists with its version but whose command does not run (npm 11.17+ skipped its install script) shows as `<version> (broken)` in the menu and is selected for an update by default; the update reinstalls it with the script allowed. Selecting oh-my-opencode also selects `@opencode/cli` when it is not installed or broken.
- **The Windows addon base must actually run** (`install_coding_tools.bat`): oh-my-opencode is refused unless `opencode --version` succeeds, not only when an `opencode` is on PATH.

## [1.15.2] - 2026-12-05

### Fixed

- **Antigravity "upgrade" now actually upgrades** (`install_coding_tools.sh`): the official `install.sh` never overwrites an existing `~/.local/bin/agy` — it prints a notice and exits 0 — so the installer's upgrade changed nothing while reporting it as upgraded. An existing `agy` is now updated through its own `agy update` subcommand, the version is re-read afterwards, and a failed update is reported as a failure together with the tool's own output. A fresh install still uses the native installer. The Windows `.bat` Antigravity path is unchanged.
- **Windows PowerShell lookups work again** (`install_coding_tools.bat`): five `powershell -Command "param($p)…" -p "value"` calls never bound their argument (PowerShell 5.1 treats `-p` as a command, so `$p` stayed null). The Claude Code Authenticode check therefore always ended at "could not be verified" and never reached its `Valid` or `HashMismatch` branches, and the oh-my-opencode plugin-spec, pinned-version and cache lookups always fell back to `findstr`. The calls now use `& { param($p) … } "value"`. Measured on a real `claude.exe`: the old form left the status empty, the new form reads `Valid`.
- **A global npm install must produce a working command** (`install_coding_tools.sh`): after an npm tool is installed or updated, its command is run once with `--version` (bounded to 20 seconds). When it fails, the installer prints the tool's own output and reports a failure instead of `SUCCESS`. The check covers the npm tools the menu installs (`@openai/codex`, `opencode-ai`); a package without a command cannot be checked and is not failed.
- **The oh-my-opencode addon needs a working `opencode`** (`install_coding_tools.sh`): the addon is now refused when `opencode --version` fails, not only when `opencode` is missing. The earlier check asked only whether a command of that name was on PATH, and its run test looked for a command literally named `opencode --version`.

## [1.15.1] - 2026-12-05

### Fixed

- **A global npm install no longer reports success on a broken tool** (`install_coding_tools.sh`, `migrate_npm_to_nvm.sh`, `install_coding_tools.bat`): npm 11.17 and newer skip a package's own install/postinstall script during `npm install -g` unless the package is allow-listed, and the install still exits 0. The installer therefore printed `SUCCESS` while the tool was unusable — `opencode-ai@1.19.6` kept a 479-byte placeholder at `bin/opencode.exe` and `opencode --version` failed with "opencode-ai's postinstall script was not run"; `@ast-grep/cli` lost its postinstall the same way and warned on every run. Every global npm install/update of a selected package now passes `--allow-scripts=<package name>` — the bare name only, never a version, tag or range. The eight install sites in `install_coding_tools.sh` (seccomp filter, Playwright CLI, ast-grep, the `npm` tool installs and updates, and the oh-my-opencode package upgrade) go through a new `npm_global_install` helper, and `migrate_npm_to_nvm.sh` passes the flag on both of its installs and in its `--dry-run` message. The sites that install npm itself and every `uninstall -g` are unchanged. On Windows the flag is passed only when the active conda environment's npm is 11.17 or newer; when the npm version is unknown or cannot be parsed, no flag is passed.
  - Known limitation: an install that is already broken (the placeholder binary is already on disk) is not detected or repaired by this release.
- **oh-my-opencode no longer always shows "Not Installed"** (`install_coding_tools.sh`, `install_coding_tools.bat`): the plugin registers itself in `~/.config/opencode/opencode.json` as `"plugin": ["oh-my-openagent@latest"]`, but the installer only accepted entries starting with `oh-my-opencode`. Both names are now accepted everywhere the plugin entry is looked up: the python3, jq and grep lookups and the pinned-version fallback in `get_installed_addon_version`, the already-registered check in `install_oh_my_opencode`, and the Windows `:get_oh_my_opencode_plugin_spec` / `:get_installed_addon_version` equivalents. The npm package name stays `oh-my-opencode`, and existing `oh-my-opencode` entries keep working.
- **The oh-my-opencode install no longer fails validation** (`install_coding_tools.sh`, `install_coding_tools.bat`): the addon's install command rejects a non-interactive run that omits `--gemini` (`Validation failed: --gemini is required (values: no, yes)`), a flag the installer stopped passing in v1.12.0. A fresh install therefore failed after printing a warning, and the reinstall step of an upgrade failed the same way. The flag builder passes `--gemini=no` again; Gemini CLI itself stays retired.

## [1.15.0] - 2026-11-05

### Changed

- **Linux/WSL npm is now conda-independent** (`install_coding_tools.sh`): every npm-managed tool (`@openai/codex`, `opencode-ai`), the `npm` row, and the npm-based helpers (seccomp filter, Playwright CLI, ast-grep) now install, detect, update, and remove through ONE npm — `~/.local/bin/npm` — run by the node that `~/.local/bin/node` resolves to (an nvm-managed Node.js LTS). Whichever conda environment is active, base included, the installer, `codex update`, and a plain `npm install -g` therefore land in the same global prefix. The new resolver (`resolve_npm_toolchain`) requires: `~/.local/bin/node` resolves to an executable node that runs and is >= 22.9.0; `~/.local/bin/npm` is executable and `npm --version` runs; the npm symlink resolves inside that node's install; and `npm prefix -g` equals the node's prefix. There is no conda and no system (`/usr/bin`) npm fallback. On success the node's `bin/` directory is put first on the installer's PATH, so npm's `#!/usr/bin/env node` shebang never picks up a conda env's node. The result is resolved once per run. When a check fails, the installer names it and prints the nvm setup commands.
- **Engine-aware npm selection uses the resolver's node** instead of the conda env's node, so the `npm` row offers (and installs) the newest npm the nvm node can run. The picker still fails open.
- **Menu versions for npm tools reflect only the nvm prefix** (`npm list -g` of `~/.local/bin/npm`).
- **The base conda environment is no longer refused at startup**, and the script also runs with no conda at all. Only the steps that would `conda install` INTO the active environment (the `gh` / `jq` dependencies of moai-adk) are skipped, with a warning, when base is active or no environment is active, because conda would default to base there too.
- User-facing messages now say "nvm npm (~/.local/bin/npm)" instead of "conda npm".

### Added

- **Leftover conda copies of an npm tool are reported** after it is installed or updated: the installer scans `<conda_root>/envs/*/lib/node_modules/<pkg>` and `<conda_root>/lib/node_modules/<pkg>` and prints each copy's path and version. It then asks `[y/N]` whether to remove the copy with that environment's own npm (`<env>/bin/npm uninstall -g --prefix <env> <pkg>`). The answer defaults to No: nothing is removed in `--yes` mode or on a closed/non-interactive stdin, and when that environment's npm/node cannot run, the installer prints the manual command instead. Skipped silently when conda is absent.
- **`codex_wrapper.sh`** (new, tracked): the `codex` entry point that runs the one nvm-managed `@openai/codex` through `~/.local/bin/node`, whatever conda env is active. `setup.sh` deploys it to `~/.local/bin/codex`, using the usual copy + backup to `~/.local/bin.backup/`, **only** when `~/.local/bin/node` resolves to an executable node. Otherwise it skips with an info line, so a machine still on the conda layout keeps its codex. The summary lists it when the deployed file matches.
- **`migrate_npm_to_nvm.sh`** (new): one-run, re-runnable move of an existing Linux/WSL machine to this layout. It installs the latest Node LTS via nvm (`--reinstall-packages-from` the current version), sets the nvm default, re-points `~/.local/bin/{node,npm}`, updates npm, and runs `setup.sh --force`. It stops if the codex wrapper did not land. It then makes sure every managed npm tool has a working nvm copy before offering to remove its conda copies (a single `[y/N]` for all, then per copy; default No), and prints a verification table of which `codex`/`npm` each shell kind resolves. `--dry-run` previews everything. Network and long-running steps are time-bounded and Ctrl-C-safe.

### Removed

- The conda Node.js/npm repair path from the npm flow (v1.14.3): `conda_install_nodejs`, `bootstrap_npm_from_registry`, `get_conda_node_version`, `get_conda_node_path`, `get_conda_npm_path`, and `get_conda_env_bin_dir` (all unreferenced after the change).

### Unchanged

- **Windows**: `install_coding_tools.bat` stays conda-scoped; only its version banner changed. `setup.bat` likewise only had its version bumped. `auto_install_coding_tools` is unchanged.

## [1.14.6] - 2026-07-22

### Added

- **Post-install detection of a shadowed older moai** (`install_coding_tools.sh` + `install_coding_tools.bat`): moai's native installer writes to a fixed location, but an older moai left at a previous install location (e.g. `~/.local/bin/moai` / `%USERPROFILE%\.local\bin\moai.exe`, from before moai relocated to `%LOCALAPPDATA%\Programs\moai`) can sit earlier on PATH and shadow the freshly-installed copy — so `moai --version` keeps reporting the stale version and the installer emitted a false "version did not change" warning. After a moai install, the installer now enumerates every resolvable `moai` (all PATH hits plus the recorded ownership marker), reports the **newest** version found (removing the false warning), and — when the PATH winner is strictly older than a newer copy elsewhere — warns naming both locations and offers to remove the stale copy. Removal is consent-gated `[y/N]` defaulting to No, matching the existing insecure-download prompt: it never deletes in non-interactive (`--yes`) mode, never on a closed stdin, never the newest/only copy, and only ever the single resolved shadowing file.

## [1.14.5] - 2026-07-22

### Fixed

- **Engine-aware npm selection now works on Windows conda** (`install_coding_tools.bat`): v1.14.4's engine-aware npm picker was silently inert on Windows. On Windows conda/miniconda, `node.exe` and `npm` live in the environment **root** (`...\envs\<name>\node.exe`), but `probe_conda_npm` looked for them only under `Scripts\` and `Library\bin\`. As a result `CONDA_NODE` was never set, the picker hit its `if not defined CONDA_NODE goto npmpick_legacy` guard, and the legacy fallback returned the **unfiltered** `latest` dist-tag — so a machine on a non-LTS Node (e.g. 24.10.0, which npm 12's `^22.22.2 || ^24.15.0 || >=26.0.0` excludes) was still offered `npm@12.0.1` and still failed with `EBADENGINE`. `probe_conda_npm` now checks the environment root first (then `Scripts\`, then `Library\bin\`) for both `node.exe` and `npm`, matching the Unix twin's env-local resolution. With `CONDA_NODE` resolved, the picker runs and returns the newest compatible npm (11.18.0 for Node 24.10.0). The Unix path (`install_coding_tools.sh`) was already correct — this was Windows-only.
  - Known limitation: when the picker genuinely cannot run (no conda Node found anywhere, or the registry is unreachable), the legacy fallback still returns the unfiltered `latest` tag. Deselect the npm row if that ever offers an incompatible version.

## [1.14.4] - 2026-07-20

### Fixed

- **npm upgrades no longer ignore `engines.node`** (`install_coding_tools.sh` + `install_coding_tools.bat`): the installer offered whatever npm's `latest` dist-tag pointed at, without checking whether the conda environment's Node.js could actually run it. On an environment with an odd-numbered (non-LTS) Node — for example Node 25.x — selecting the npm row produced `npm error code EBADENGINE ... Required: {"node":"^22.22.2 || ^24.15.0 || >=26.0.0"}` and the upgrade failed. The installer now resolves the newest npm whose `engines.node` accepts the environment's own Node (via `get_conda_node_path`, not the first `node` on `PATH`) and offers that instead, so the menu never presents a version that cannot be installed. Four install sites were switched from the `npm@latest` tag to the resolved pinned version — the menu upgrade action, the npm-below-minimum path in the prerequisite chain, and both Windows equivalents — so the command that runs always matches the version the menu displayed. `bootstrap_npm_from_registry` (added in v1.14.3) selects through the same path, so the npm repair routine can no longer force-install an incompatible npm into the environment it was invoked to fix. Every failure mode degrades to the previous behaviour rather than blocking: no network, no resolvable conda Node, an unparseable registry document, unsupported range syntax, or no compatible match all fall back to the `latest` tag. Bandwidth is two-stage — a ~65 KB single-version lookup settles the common case, and the 2.3 MB abbreviated packument is fetched only when `latest` is genuinely incompatible.
- **Pre-release versions are no longer treated as equal to their final release** (`install_coding_tools.sh` + `install_coding_tools.bat`): version comparison discarded any pre-release suffix, so an installed `3.0.0-rc12` compared equal to a released `3.0.0` and the tool was reported as up to date when an update existed. Installed-version extraction now preserves the suffix, and comparison implements SemVer 2.0.0 precedence — a version without a pre-release outranks one with it, and pre-release identifiers compare left to right. Undotted `rcN` identifiers sort numerically (`rc9` before `rc10` before `rc12`) rather than by strict ASCII, which would otherwise rank `rc10` below `rc2` and invert most release-candidate schemes. On Windows the comparison previously depended on a PowerShell `[version]` cast throwing on any pre-release string and falling into its `catch`; that produced the right answer for an outdated pre-release but the wrong one for a newer one, where an installed `3.1.0-rc1` against a released `3.0.0` would have been offered as an "upgrade" that was actually a downgrade. Both platforms now share one comparator and agree on every case.

## [1.14.3] - 2026-07-12

### Fixed

- **Self-healing conda Node.js/npm prerequisite** (`install_coding_tools.sh` + `install_coding_tools.bat`): the installer previously assumed `conda install "nodejs>=22.9.0"` always produced a working npm, which fails on real-world conda environments — an outdated node paired with an npm it cannot run, a nodejs build shipped without npm, or a conda solver that refuses the pinned spec. Users had to update Node.js and reinstall npm by hand. `ensure_npm_prerequisite` is now a node-first repair sequence:
  1. **Env-local node check** (`.sh`): the version gate now reads `$CONDA_PREFIX/bin/node` explicitly (new `get_conda_node_path` / `get_conda_env_bin_dir` helpers) instead of the first `node` on PATH, so a newer system/nvm node can no longer mask an outdated conda node (the `.bat` already probed `CONDA_NODE`).
  2. **Conda retry ladder** (both platforms, new `conda_install_nodejs` / `:conda_install_nodejs`): when the pinned `conda install "nodejs>=22.9.0"` solve fails (dependency conflicts in older envs), the installer retries with `conda update nodejs`, then an unpinned `conda install nodejs`, before failing with manual guidance.
  3. **npm must run, not merely exist** (both platforms): npm is validated by executing `npm --version`; a present-but-broken npm (typically left behind by a node upgrade) is no longer a hard error.
  4. **Manual npm bootstrap fallback** (both platforms, new `bootstrap_npm_from_registry` / `:bootstrap_npm_from_registry`): when npm is missing or broken even though Node.js is current, the installer downloads the official npm tarball from `registry.npmjs.org` (TLS-pinned curl) and has the environment's own node run `npm-cli.js install -g --force npm@<latest>` — installing npm into the conda env prefix. This automates the manual "update node first, then install npm" recovery.


## [1.14.2] - 2026-06-29

### Added

- **`setup.sh` announces the deployed installer version**: the deployment summary now prints `Installed installer version: vX.Y.Z` (parsed from the deployed `install_coding_tools.sh` header via a new `get_installer_version` helper) and appends the version inline next to each installed script path. Previously the summary listed only paths, so it was not obvious which installer version had just been deployed.

## [1.14.1] - 2026-06-29

### Added

- **Antigravity latest-version detection**: the menu can now show and compare Antigravity CLI's latest version. `get_latest_version` (`.sh`) and `:get_latest_native_version` (`.bat`) query Antigravity's official release manifest (`https://antigravity-cli-auto-updater-…run.app/manifests/<platform>.json` — the same Cloud Run auto-updater endpoint its own installer uses) and parse the `version` field. Platform is detected the same way the official installer does (`linux_amd64` / `darwin_arm64` / `windows_amd64`, etc.). Previously Antigravity always showed "Latest: Unknown" because only `claude-code` and `moai-adk` had a latest-version source. Fetch failures degrade gracefully back to "Unknown" (no regression).

## [1.14.0] - 2026-06-29

### Removed

- **Google Jules CLI**: dropped `@google/jules` from the tool menu in both `install_coding_tools.sh` (TOOLS array) and `install_coding_tools.bat` (`TOOL_5` + property block; `TOOLS_COUNT` 7 → 6, with `opencode-ai`/`oh-my-opencode` renumbered to indices 5/6), and removed its row from the README Supported Tools table. Removed per user request.

### Fixed

- **Antigravity remove path on Windows**: `install_coding_tools.bat` deleted `%USERPROFILE%\.local\bin\agy.exe` on uninstall, but the Windows Antigravity installer places the binary at `%LOCALAPPDATA%\agy\bin\agy.exe` — so "remove Antigravity" silently no-opped. Removal now targets the correct `%LOCALAPPDATA%\agy\bin\agy.exe`. The Linux `.sh` path (`~/.local/bin/agy`) was already correct and is unchanged.
- **Antigravity version detection on Windows**: detection relied solely on `where agy` (PATH); immediately after install `agy` is not yet on the active PATH (the installer updates the registry PATH, which needs a new terminal), so the menu showed "Not Installed". A fallback now checks `%LOCALAPPDATA%\agy\bin\agy.exe` directly.
- **Cosmetic stderr leak on Claude Code upgrade (Windows)**: the npm-migration probe (`:check_npm_claude_code`) leaked a "The filename, directory name, or volume label syntax is incorrect" line during the Claude Code upgrade path; the call's stderr is now redirected to nul. The upgrade itself was always succeeding; this only removes the spurious message.

## [1.13.1] - 2026-06-29

### Fixed

- **WSL → Windows account detection (`setup.sh`)**: when WSL Windows-interop is disabled (`/proc/sys/fs/binfmt_misc/WSLInterop` absent, so `cmd.exe`/`powershell.exe` cannot run), `get_windows_username()` fell through to a `/mnt/c/Users` scan that picked the alphabetically-first non-system directory — `Administrator`, a built-in account whose profile is not writable — causing the Windows-side install to fail with `mkdir … Permission denied`. The fallback now skips built-in accounts (`Administrator`, `WDAGUtilityAccount`, `systemprofile`, `LocalService`, `NetworkService`), prefers an exact `$USER` match, and otherwise selects the writable, most-recently-used profile by `NTUSER.DAT` mtime. A new `WIN_USER` environment override takes priority (`WIN_USER=<name> ./setup.sh`), and the detected account is printed with an override hint.

## [1.13.0] - 2026-06-29

### Security

- **Consent-gated insecure download fallback (Windows)**: the `.bat` download paths for Claude Code, MoAI-ADK, and Antigravity previously fell back to `curl -k` (certificate verification disabled) automatically on the first TLS failure, silently exposing the download to man-in-the-middle tampering. A new `:confirm_insecure_download` prompt now requires explicit `y/N` consent before any `-k` retry and defaults to abort (a closed/redirected stdin fails safe). The `--ssl-no-revoke` first attempt is unchanged.
- **Authenticode tamper gate (Windows)**: `:best_effort_verify_claude_signature` now returns non-zero on Authenticode `HashMismatch` (the binary was modified after signing); both Claude install call sites delete the suspect `claude.exe` and abort. `Valid` passes; `NotSigned`/`NotTrusted`/`UnknownError` warn only, so legitimate unsigned or corporate-trust installs are not broken. (A literal pre-execution gate on the installer is not achievable: `install.cmd` is an unsignable batch file and `claude.exe` does not exist until it runs.)

### Added

- **Distinct "upgrade" action state (Windows)**: `install_coding_tools.bat` gained `ACTION_UPGRADE=3`, so an installed-but-outdated tool displays "upgrade" (cyan, `[U]`) instead of "install" — matching the `.sh` 4-state cycle (skip → upgrade → remove → skip). The action summary shows a separate "Upgrade:" section and the result shows an "Upgraded:" count. Behavior is unchanged (upgrade and install run the same installer); this is a display/UX parity fix.
- **Complete oh-my-opencode provider flags**: `build_ohmy_flags_*` now emit all nine documented provider flags, adding `--opencode-go=no`, `--kimi-for-coding=no`, `--vercel-ai-gateway=no` (verified against the official install guide). They default to `no`, so this is completeness with no behavioral change.

### Changed

- **`install_coding_tools.bat` normalized to uniform CRLF**: the file mixed legacy `\r\r\n` and `\r\n` line endings; it is now uniformly `\r\n` (parse-equivalent for cmd.exe; content unchanged, proven by a byte-level content-identity check).
- **`setup.bat` documents its divergence from `setup.sh`**: a header note plus a closing message explaining that the Windows deployer only copies the script (PATH/alias auto-config is `setup.sh`-only) and printing the directory to add to PATH.

### Fixed

- **oh-my-opencode → opencode-ai auto-select on upgrade (Windows)**: `resolve_addon_dependencies` only auto-selected the required `opencode-ai` when oh-my-opencode was set to install; it now also fires on upgrade, and reads the dependency's state via delayed expansion (the previous parse-time `%var%` reads inside the block were stale).

---

## [1.12.0] - 2026-06-27

### Added

- **Antigravity CLI** (replaces the retired Gemini CLI): installed as a native binary via Google's official bootstrapper. Unix/WSL curls `https://antigravity.google/cli/install.sh` (`run_antigravity_installer()`); Windows downloads `https://antigravity.google/cli/install.cmd` and runs it through `:install_tool_antigravity` → `:run_cmd_script_isolated`. The bootstrapper writes the `agy` command to `~/.local/bin`, performs its own SHA-512 manifest verification of the downloaded binary, and self-updates in the background. Native version detection uses `agy --version`; removal deletes `~/.local/bin/agy`.

### Removed

- **Gemini CLI** (`@google/gemini-cli`): dropped from both installers (tool index 4 in each) — Google has retired it. Its oh-my-opencode `--gemini` auto-detect (`command -v gemini` / `where gemini`) **and** the static `--gemini=no` flag were both removed. The `--gemini=yes|no` flag IS documented in oh-my-opencode's official install guide (it configures Gemini model integration), but `--gemini=no` is the default — so omitting it is behaviorally safe, and with Gemini CLI retired `=no` is the desired value either way. The flag was removed to reduce noise, not because it was invalid. (An earlier draft of this entry incorrectly claimed the flag never existed; that was wrong — npm `package.json` doesn't list CLI flags, but the install guide does.)

---

## [1.11.0] - 2026-04-23

### Removed

- **MoAI-ADK bootstrapper same-origin checksum verification**: Removed `fetch_moai_checksum()` / `MOAI_CHECKSUM_URL` from `install_coding_tools.sh` and the parallel `:fetch_moai_checksum` label + `MOAI_CHECKSUM_URL` from `install_coding_tools.bat`. The check had three defects:
  1. **Always failed.** The upstream moai-adk repo never published `install.sh.sha256` / `install.ps1.sha256`, so the fetch returned HTTP 404 on every install and printed two spurious `[WARNING]` lines.
  2. **Security theater even if the file existed.** Both the bootstrapper and the hash would come from the same trust root (`github.com/modu-ai/moai-adk@main`). Same-origin checksums provide no additional integrity guarantee — an attacker who can tamper with the payload can tamper with the hash.
  3. **Redundant.** The MoAI-ADK installer itself verifies the SHA-256 of the downloaded binary tarball against a hash committed to its release metadata, which is the check that actually protects the installed artifact. That verification is unchanged and continues to run (`[INFO] Verifying checksum... [SUCCESS] Checksum verified`).

  Integrity of the bootstrapper download remains enforced via `curl --proto '=https' --tlsv1.2` (TLS to GitHub). Net effect: cleaner install output, no loss of security.

---

## [1.10.0] - 2026-03-22

### Fixed

- **Claude Code CLI installation failure on Windows**: The Anthropic `install.cmd` script could terminate or corrupt the parent installer session. Third-party batch installers are now executed in an isolated child `cmd.exe` via `:run_cmd_script_isolated`, preventing session contamination.
- **npm global list check syntax**: Removed extraneous parentheses wrapping the `for /f` loop in `:is_claude_in_npm` that caused parse errors on some Windows configurations.

---

## [1.9.13] - 2026-03-14

### Removed

- **Claude installer checksum verification**: Removed `fetch_claude_checksum()` and associated `CLAUDE_CHECKSUM_URL` / `FALLBACK_CLAUDE_SHA256` from both `.sh` and `.bat`. Anthropic does not publish checksums for `install.sh` or `install.cmd`, so the fetch always failed and produced two WARNING lines every time Claude Code was installed. HTTPS with TLS 1.2 still provides transport integrity. MoAI-ADK checksum verification is unaffected (GitHub-hosted).

---

## [1.9.12] - 2026-03-14

### Fixed

- **clear screen crash**: The `clear` command in `install_coding_tools.sh` outputs "terminals database is inaccessible" on systems where the terminfo database is missing or the `$TERM` entry is absent (e.g., fresh Ubuntu 24.04). Added `2>/dev/null` with ANSI escape sequence fallback (`\033[2J\033[H`) so the screen clears regardless.

---

## [1.9.11] - 2026-03-14

### Added

- **Auto PATH configuration**: `setup.sh` now always adds `~/.local/bin` to PATH in the user's shell config (previously required `--configure-path` flag)
- **CLI convenience aliases**: `setup.sh` automatically adds the following aliases to the shell config:
  - `ccdd` -> `claude --dangerously-skip-permissions`
  - `claudeD` -> `claude --dangerously-skip-permissions`
  - `codexD` -> `codex --dangerously-bypass-approvals-and-sandbox`
- All shell config modifications are idempotent (skip if already present)

### Changed

- `--configure-path` flag is now legacy (PATH is always configured automatically)

---

## [1.9.10] - 2026-03-14

### Fixed

- **setup.sh tput crash**: `tput setaf` fails with "unknown terminal" on systems where the terminfo database lacks the current `$TERM` entry (e.g., fresh Ubuntu 24.04 with `TERM=xterm` but no `ncurses-term` package). Since `setup.sh` uses `set -euo pipefail`, this aborted the entire script. Added `tput colors >/dev/null 2>&1` probe to the color initialization guard so it falls through to empty (no-color) strings when tput can't query the terminal.

---

## [1.9.9] - 2026-03-11

### Fixed

- **Conda command detection**: On fresh installs (e.g., Ubuntu 24.04), `conda` is set up as a shell function via `conda init` in `.bashrc`. When the installer runs as a child process (`./install_coding_tools.sh`), shell functions are NOT inherited even though `CONDA_PREFIX` and `CONDA_EXE` env vars are. This caused "conda not found" errors despite an active conda environment. Added `resolve_conda_cmd()` that tries: `command -v conda` → `$CONDA_EXE` → `$CONDA_PREFIX` parent paths → common fallback paths (`~/miniconda3`, `~/anaconda3`, `~/miniforge3`, etc.)

### Changed

- All bare `conda` invocations now use the resolved `$CONDA_CMD` path variable
- Added `miniforge3` to conda fallback detection paths

---

## [1.9.7] - 2026-03-08

### Changed

- **Tool ordering**: Claude Code CLI moved before MoAI Agent Development Kit in the menu since MoAI-ADK requires Claude Code CLI
- **Installation sequence**: Claude Code CLI is now installed before MoAI-ADK when both are selected

### Added

- **MoAI-ADK dependency check**: Installation of MoAI-ADK now validates that Claude Code CLI (`claude` command) is available on PATH; shows clear error message and fails gracefully if missing

---

## [1.9.6] - 2026-03-08

### Fixed

- **Action summary display (Windows)**: Removed broken `%%inst%%` double-indirection inside `for /L %%i` loops that caused `%%i` for-variable collision, showing "2nst" instead of version strings like "2.6.12"
- **curl SSL certificate error (Windows)**: Added `--ssl-no-revoke` flag and `-k` insecure fallback for environments where curl cannot verify GitHub SSL certificates
- **"Filename, directory name" error (Windows)**: Added stderr suppression to `check_npm_claude_code` and `resolve_conda_npm` to prevent cosmetic error messages during Claude Code installation

### Changed

- **Version sync**: All scripts and documentation updated to v1.9.6

---

## [1.9.5] - 2026-03-08

### Fixed

- **Version display sync**: Banner version in `.sh` (was v1.9.3) and `.bat` (was v1.8.1) now correctly show current version
- **Error handling**: `remove_oh_my_opencode` calls during addon upgrade and opencode-ai removal now check return codes and warn on failure instead of failing silently
- **CHANGELOG cleanup**: Merged duplicate v1.7.20 and v1.7.0 entries; fixed v1.7.1 ordering

### Added

- **Windows GitHub CLI auto-installation**: `install_coding_tools.bat` now auto-installs `gh` via conda-forge when moai-adk is selected (parity with `.sh`)
- **Windows GitHub auth reminder**: Shows `gh auth login` reminder after moai-adk installation on Windows
- **oh-my-opencode in README**: Added to Supported Tools table

### Changed

- **Version sync**: All scripts and documentation updated to v1.9.5 (setup.sh, setup.bat were at 1.9.1; README was at v1.9.3)

---

## [1.9.4] - 2026-02-26

### Added

- **ast-grep auto-installation**: After MoAI-ADK installation, the installer now automatically checks for ast-grep and installs it via npm if not present. ast-grep is required for MoAI-ADK security scanning features.

---

## [1.9.3] - 2026-02-19

### Fixed

- **oh-my-opencode npm package update**: Addon upgrade now runs `npm install -g oh-my-opencode@latest` before reinstalling the plugin. Previously, the addon type only ran plugin registration without updating the npm package.

### Changed

- **Required provider flags**: oh-my-opencode v3.7.4+ requires `--claude`, `--gemini`, `--copilot` flags. Auto-detect function now always includes these required flags.
- **Upgrade flow**: Added explicit upgrade message and npm package update step for oh-my-opencode addon.

---

## [1.9.2] - 2026-02-19

### Fixed

- **oh-my-opencode installation return codes**: `install_oh_my_opencode()` and `remove_oh_my_opencode()` now return 1 on failure instead of silently returning 0 (success).
- **Windows batch return codes**: `:install_oh_my_opencode` and `:remove_oh_my_opencode` now properly exit with error code on failure.

### Changed

- **oh-my-opencode auto-detect providers**: Removed hardcoded `--XXX=no` flags. oh-my-opencode now auto-detects installed tools (OpenAI, zai-coding-plan, etc.) instead of disabling all optional plugins.
- **Preserve config on update**: Existing `oh-my-opencode.json` configuration is preserved during reinstall operations.
- **Interactive provider prompt**: New installations now prompt for provider selection before running the installer.

---

## [1.9.1] - 2026-02-18

### Fixed

- **oh-my-opencode installed version precedence**: `install_coding_tools.sh` and `install_coding_tools.bat` now prioritize the active conda env's global npm-installed `oh-my-opencode` version over cache/spec fallbacks.
- **Batch parity**: Windows addon version detection now mirrors Unix behavior (npm global -> OpenCode cache -> pinned spec -> Unknown).

---

## [1.9.0] - 2026-02-18

### Fixed

- **oh-my-opencode installed version**: Installed version now reads the resolved version from OpenCode cache (`$XDG_CACHE_HOME/opencode/package.json` or module `package.json`) instead of mirroring npm registry "latest".
- **Legacy flag support**: `install_coding_tools.sh` accepts `--skip-system-npm` as a deprecated no-op for backward compatibility.
- **setup.sh safety**:
  - Avoids prompting when stdin is not a TTY (uses default choice)
  - Backs up shell config before appending PATH entry
  - Refuses to overwrite symlinks or non-file targets
  - WSL Windows-path install failure is non-fatal (Unix install still completes)

---

## [1.8.1] - 2026-02-15

### Added

- **jq auto-installation for moai-adk**: Automatically installs `jq` via conda-forge when moai-adk is selected
  - Prevents corruption of `~/.claude/settings.json` by moai-adk installer
  - Without jq, moai-adk falls back to sed-based JSON editing which breaks pretty-printed JSON
  - Installs via `conda install -c conda-forge jq` if jq is not available
  - Shows warning if installation fails, prompting manual installation

---

## [1.8.0] - 2026-02-14

### Fixed

- **Windows oh-my-opencode detection**: Added fallback text search when PowerShell JSON parsing fails
- **Windows oh-my-opencode verification**: Added post-install verification to confirm plugin registration
- **Windows npm version comparison**: Fixed delayed expansion in version comparison (was using `%VAR%` instead of `!VAR!`)
- **Windows npm cache invalidation**: Invalidate npm list cache after package removal to prevent stale "installed" status

---

## [1.7.21] - 2026-02-14

### Added

- GitHub CLI (`gh`) auto-installation when moai-adk is selected
  - Checks if `gh` is already installed before attempting installation
  - Installs via `conda install -c conda-forge gh` if missing
- Post-installation reminder to authenticate with `gh auth login` before using moai commands

---

## [1.7.20] - 2026-02-14

### Fixed

- Normalized line endings in `install_coding_tools.bat` to consistent CRLF format (prevents mixed CRLF/LF issues when editing on different platforms)

---

## [1.7.19] - 2026-02-11

### Changed

- Fix Windows batch tool-index shifting to use dynamic `TOOLS_COUNT` instead of a hardcoded value.
- Align version references across installer scripts and documentation.
- Remove stale release/tool references in comments/docs.

---

## [1.7.18] - 2026-02-09

### Changed

- Enforce Node.js >= 22.9.0 inside conda when npm tools are selected; npm still self-updates via `npm install -g npm@latest`.
- Remove system-level npm requirement; only conda npm/Node is needed.
- Align MoAI install with native installer and clean up pip-installed moai-adk before install/update.
- Remove `mistral-vibe` from tool list (no uv-managed tools remain).

---

## [1.7.17] - 2026-02-07

### Added

- Automatic Playwright MCP server installation for Claude Code browser automation
  - Checks ~/.claude.json for existing playwright MCP configuration
  - Uses "claude mcp add playwright --scope user" to enable globally
  - Playwright MCP becomes available in ALL projects after installation
- New install_playwright_mcp() function for managing Playwright MCP server

### Changed

- setup_claude_sandbox() now also installs/enables Playwright MCP server globally
- Claude Code installation now includes: Playwright CLI, Playwright MCP, seccomp filter, and bubblewrap check

---

## [1.7.16] - 2026-02-07

### Added

- Automatic Playwright CLI installation/update for Claude Code browser automation
  - Installs @playwright/cli via npm when Claude Code is installed or updated
  - Automatically updates Playwright CLI to latest version on each Claude Code update
- New install_playwright_cli() function for managing Playwright CLI dependencies

---

## [1.7.15] - 2026-02-07

### Added

- Automatic seccomp filter installation/update for Claude Code sandbox security
  - Installs @anthropic-ai/sandbox-runtime via npm when Claude Code is installed or updated
  - Automatically updates seccomp filter to latest version on each Claude Code update
- System-level bubblewrap check with installation instructions (optional, non-blocking)
- New setup_claude_sandbox() function called after Claude Code installation/updates

### Changed

- Claude Code installation now includes sandbox dependency setup
- Claude Code updates (via `claude update` or re-install) now refresh seccomp filter

---

## [1.7.14] - 2026-02-07

### Fixed

- log_warning() now outputs to stderr instead of stdout (prevents warning messages from being captured by command substitution)
- MoAI-ADK update now works correctly - previously failed with checksum mismatch due to log_warning output being captured as expected checksum value
- log_warning() now consistent with log_error() which already outputs to stderr

---

## [1.7.13] - 2026-02-07

### Fixed

- oh-my-opencode installed version detection now correctly checks `.plugin` (singular) instead of `.plugins` (plural) in opencode.json
- jq query now uses `startswith("oh-my-opencode")` to match plugin entries with version specifiers (e.g., "oh-my-opencode@latest")
- oh-my-opencode installation now checks if plugin is already registered in opencode.json before attempting the broken upstream installer
- When oh-my-opencode is already registered, the installer skips the install command and reports success

---

## [1.7.12] - 2026-02-07

### Fixed

- oh-my-opencode installed version now correctly detected via plugin registration in ~/.config/opencode/opencode.json
- Previously, version detection incorrectly checked npm global packages (oh-my-opencode is not installed as a traditional global npm package)
- Addon version detection now uses the same npm registry query for both latest and installed versions

---

## [1.7.11] - 2026-02-07

### Fixed

- oh-my-opencode now shows actual version number (e.g., 3.3.1) instead of "Unknown"
- Addon packages correctly query npm registry for latest version
- Installed version detection now checks npm global packages for addons

---

## [1.7.10] - 2026-02-07

### Changed

- Renamed "OpenCode Addons (oh-my-opencode)" to "OpenCode - oh-my-opencode" for cleaner menu display

### Fixed

- oh-my-opencode now shows "latest" instead of "Unknown" for version
- Addon versions are not tracked on npm registry, so they display "latest" for both installed and latest

---

## [1.7.9] - 2026-02-07

### Added

- oh-my-opencode added as a separate menu item (positioned after opencode-ai)
- New "addon" manager type for optional add-on packages
- Dependency check: oh-my-opencode installation requires opencode-ai to be installed first

### Changed

- oh-my-opencode is no longer automatically installed with opencode-ai
- Users can now choose whether to install oh-my-opencode independently

### Fixed

- oh-my-opencode installation no longer dumps minified JavaScript source code to console
- Verbose output from bunx/npx during oh-my-opencode installation is now suppressed (stderr redirected to /dev/null)
- oh-my-opencode errors now show clean warning messages instead of raw stack traces

---

## [1.7.8] - 2026-02-07

### Fixed

- Fixed "unbound variable" error when upgrading tools (upgrade_success, upgrade_fail)
- The upgrade action state variables were not initialized in run_installation function
- Installer now correctly completes when upgrade operations are performed

---

## [1.7.7] - 2026-02-07

### Fixed

- Fixed npm detection in custom conda environments (e.g., environments created with `conda create`)
- Previously, npm was incorrectly shown as "Not Installed" in non-base conda environments
- The validation logic incorrectly required `bin/conda` to exist in each environment, but conda binary only exists in base environment
- Now correctly validates by checking for `bin/npm` directly instead of `bin/conda`

---

## [1.7.6] - 2026-02-07

### Changed

- npm (Node Package Manager) now always appears in the menu, even when not installed
- When an outdated version is installed, the action shows "upgrade" instead of "install" for better UX
- Added "upgrade" action state with cyan [↑] indicator in the menu
- Tool cycling for outdated tools now goes: skip -> upgrade -> remove (previously: skip -> install -> remove)

### Fixed

- npm menu item no longer requires npm to be pre-installed to appear in the menu
- Action summary now distinguishes between "Install" and "Upgrade" operations
- Result display now shows "Upgraded" count separately from "Installed" count

---

## [1.7.5] - 2026-02-07

### Security

- Claude installer scripts are integrity-checked with SHA-256 before execution on both shell and batch installers.
- MoAI-ADK installer keeps tracking upstream `main` installer script for automatic release-flow compatibility.

### Fixed

- MoAI-ADK uninstall logic now removes only installer-managed paths and refuses unsafe broad PATH-based deletion.
- MoAI-ADK uninstall now returns failure on partial deletion or missing managed path instead of reporting false success.
- Windows native MoAI installation now verifies `moai` is actually available after installer execution.

---

## [1.7.4] - 2026-02-06

### Changed

- Windows batch installer no longer checks for system-level npm; npm is conda-only on Windows.
- npm installs/updates now use conda npm only; npm updates use `npm install -g npm@latest` within the active conda environment.
- System npm check remains in the shell installer for macOS/Linux/WSL.

### Fixed

- Windows semver extraction now correctly parses tool output (fixes "The string is X.Y.Z" display).
- Windows conda npm detection now resolves npm from conda env paths (Scripts/Library) and avoids false missing warnings.
- Windows batch parsing no longer fails on a warning message containing a literal `)` in a block.

---

## [1.7.1] - 2026-02-05

### Changed

- System npm check is now non-fatal: if installation/update is declined or fails, the installer warns and continues (Claude MCP features may not work until system npm is installed).
- Added `--skip-system-npm` flag for automation scenarios (e.g., `auto_install_coding_tools`) to bypass the system npm check explicitly.

---

## [1.7.0] - 2026-02-05

### Added

- npm (Node Package Manager) restored to the interactive menu as an update-only tool for visibility and manual updates.

### Changed

- System-level npm check remains mandatory for Claude MCP servers, but npm is also ensured inside the active conda environment when npm-managed tools are selected.

### Security

#### Medium - Download Security Documentation (SHELL-002, BAT-001)

- Added comments documenting installer download sources (Anthropic official, npmjs.com)
- Added Cache-Control headers for more reliable cache-busting in version queries
- Added file size validation for JSON parsing (max 10MB limit to prevent memory exhaustion)

### Fixed

#### Code Quality Improvements

- **SHELL-005**: Fixed regex escaping to properly handle `]` character in package names
- **SHELL-006**: Fixed path comparison logic to use trailing slash for proper prefix matching (avoids false matches like `/home/conda2` matching `/home/conda`)
- **SHELL-007**: Improved version parsing fallback to use word boundaries (`grep -w`) to avoid false positives
- **SHELL-008**: Added error tracking and logging for parallel subprocess failures in version prefetch

- **BAT-002**: Added documentation for encoded PowerShell commands explaining the purpose and encoding necessity
- **BAT-003**: Documented PATH manipulation behavior for conda path filtering
- **BAT-004**: Added JSON file size validation before parsing npm list output

- **SETUP-001**: Added timestamp format validation to ensure proper backup filename generation
- **AUTO-001**: Fixed environment filtering to use exact match for "base" environment (avoids excluding environments like "database" or "my-base-env")
- **FIX-001**: Added JSON file size validation (max 10MB) to prevent memory exhaustion

---

## [1.6.0] - 2026-02-05

### Changed

- System npm is now required and checked at startup on macOS/Linux/WSL; if missing or outdated, it is installed/updated via `curl -q https://www.npmjs.com/install.sh | sudo bash`.
- npm is no longer listed as an installable tool inside the interactive menu; only user-facing CLIs remain.

### Fixed

- Simplified npm prerequisite handling to avoid conda-only npm paths and ensure system-level availability.

---

## [1.5.1] - 2026-02-04

### Fixed

- Bash `printf` errors when printing bullet-style lines in the action summary/result sections (format strings starting with `-`)

---

## [1.5.0] - 2026-02-04

### Changed

- MoAI-ADK is now installed/updated via `uv tool` for consistent behavior across shells and to avoid upstream installer ANSI issues
- OpenCode AI CLI is now installed/updated via npm for consistent version detection and updates

### Fixed

- Windows batch parsing robustness when running `call :label` from `for (...) do (...)` blocks
- Duplicate `opencode-ai` native version-detection branch and brittle native parsing for `claude --version`
- `setup.bat` backup timestamps are now locale-independent

---

## [1.4.0] - 2026-01-31

### Added

- Non-interactive mode via `--yes` / `-y`
- Node.js and npm prerequisite checks with conda-friendly install/update behavior

### Changed

- Updated minimum Node.js / npm requirements for modern CLI tooling
- Improved uv tool upgrade behavior (initial install vs forced update)

---

## [1.3.0] - 2026-01-28

### Added

- `auto_install_coding_tools` to process multiple conda environments
- Deployment improvements in `setup.sh` to install helper scripts

---

## [1.2.0] - 2026-01-24

### Security

This release contains important security improvements.

#### High - GitHub API Rate Limit Handling (CRIT-002)

- Implemented exponential backoff (1s, 2s, 4s, 8s, 16s) for GitHub API calls
- Added rate limit tracking with automatic retry (max 5 retries)
- Improved error messages when rate limits are exceeded

#### Medium - Package Name Injection Prevention (MED-001)

- Fixed code injection vulnerability in package name handling
- Package names are now passed as command-line arguments instead of string interpolation
- Eliminated risk of malicious package name exploitation

#### Low - Semantic Version Comparison (LOW-01)

- Implemented proper semantic version comparison (major.minor.patch)
- Added handling for pre-release tags (-alpha, -beta, etc.)
- Fixed incorrect version ordering (e.g., 1.10.0 > 1.2.0)

### Changed

- SHA256 verification for downloaded installers is now **optional** with user confirmation prompt
- If `CLAUDE_INSTALLER_SHA256` is set, the installer will verify against that hash
- If not set, the installer shows the computed hash and prompts for confirmation before execution

### Fixed

- GitHub API rate limit errors causing installation failures
- Code injection vulnerability in package name handling
- Incorrect version comparison leading to wrong update decisions
- Windows batch parsing errors during prefetch/install (avoids `... was unexpected at this time.`)

### References

- Security fixes implemented from [SPEC-SECURITY-001](.moai/specs/SPEC-SECURITY-001/spec.md)
- Based on [OWASP Top 10 2021: A03:2021 - Injection](https://owasp.org/Top10/A03_2021-Injection/)
- Based on [CWE-20: Improper Input Validation](https://cwe.mitre.org/data/definitions/20.html)

---

## [1.1.0] - Previous Release

### Added

- Cross-platform deployment script (setup.sh) with automatic platform detection
- WSL dual-filesystem support
- Backup of existing installations
- Automatic PATH configuration helper
- Native Claude Code installer support (npm method deprecated)

### Features

- Interactive TUI with per-tool actions (install, update, remove, skip)
- Detects installed versions for npm and uv tools
- Fetches latest versions from npm and PyPI
- Supports both macOS/Linux (.sh) and Windows (.bat)

---

## [1.0.0] - Initial Release

### Features

- Initial release of the Agentic CLI Installer
- Support for multiple AI coding CLI tools
- Basic version detection and installation capabilities

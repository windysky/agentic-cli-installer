@echo off
setlocal EnableDelayedExpansion
set "SCRIPT_DIR=%~dp0"

REM ###############################################
REM Agentic Coders Installer v1.19.0
REM Interactive installer for AI coding CLI tools
REM Windows version (run in PowerShell or CMD)
REM
REM Recent improvements (v1.7.13-v1.19.0):
REM - v1.12.0: Replace retired Gemini CLI with Antigravity CLI (native agy installer);
REM            purge Gemini CLI entry + oh-my-opencode --gemini auto-detect + static --gemini=no
REM            (--gemini=no is the documented default; omitting it is safe and Gemini CLI is retired.
REM             Earlier 'never had a --gemini flag' rationale was incorrect - the flag IS documented.)
REM - v1.13.0: Security + Windows parity. Gate insecure curl -k behind consent; block the Claude
REM            binary on Authenticode HashMismatch; add distinct "upgrade" action state (ACT=3,
REM            parity with .sh); emit all 9 documented oh-my-opencode provider flags; normalize this
REM            file to uniform CRLF; document setup.bat divergence; fix oh-my-opencode->opencode-ai
REM            auto-select on the upgrade path.
REM - v1.13.1: setup.sh deployer Windows-account detection fix (no .bat code change; version sync).
REM            On WSL hosts with interop disabled, the /mnt/c/Users fallback no longer picks the
REM            alphabetically-first dir (Administrator, unwritable); WIN_USER override + built-in
REM            skip list + writable/newest-NTUSER.DAT heuristic.
REM - v1.14.0: Remove Google Jules CLI from the menu (per user request). Antigravity on Windows:
REM            remove now targets %LOCALAPPDATA%\agy\bin\agy.exe (the real Windows install path, not
REM            ~/.local/bin), version detection finds agy there before a terminal restart, and the
REM            Claude Code upgrade path no longer leaks a cosmetic "filename ... incorrect" line.
REM - v1.14.1: Add Antigravity latest-version detection via its official release manifest (the same
REM            Cloud Run auto-updater endpoint its installer uses), so the menu shows/compares its
REM            latest like the other tools; degrades to Unknown on fetch failure.
REM - v1.14.2: setup.sh announces the deployed installer version in its summary (no .bat behavior
REM            change; version sync).
REM - v1.14.3: Self-heal broken conda node/npm. Conda nodejs installs retry through a ladder
REM            (pinned install -> conda update -> unpinned install) when the pinned solve fails,
REM            and when npm is missing or does not run even though Node.js is current, npm is
REM            bootstrapped from the official registry tarball using the env's node.exe
REM            (automates the manual 'update node, then install npm' recovery).
REM - v1.11.0: Remove MoAI-ADK bootstrapper same-origin checksum (MoAI-ADK's own
REM            downstream binary verification is preserved)
REM - v1.10.0: Fix Claude Code CLI installation failure on Windows
REM - v1.8.1: Added jq auto-installation to prevent moai-adk settings.json corruption
REM - v1.7.20: Normalized line endings to CRLF for consistency
REM - oh-my-opencode plugin detection fix
REM - log_warning outputs to stderr
REM - Seccomp filter, Playwright CLI, and Playwright MCP auto-installation
REM
REM Security notes:
REM - Sanitized PowerShell file paths
REM - Secure temporary file creation with restrictive permissions
REM - TLS-pinned downloads for bootstrapper
REM ###############################################
REM - v1.14.5: Fix engine-aware npm selection on Windows conda. probe_conda_npm now finds
REM   node.exe/npm in the conda ENV ROOT (the standard Windows layout), not only Scripts\
REM   and Library\bin\; without it CONDA_NODE was unset and the picker always fell back to
REM   the unfiltered latest tag (EBADENGINE on a non-LTS node).
REM - v1.14.6: Detect an older moai shadowing the freshly-installed one on PATH. After a
REM   moai install, report the newest resolvable moai version and, if the PATH winner is an
REM   older shadowing copy, offer to remove it (consent [y/N], default No, never in --yes mode).
REM - v1.15.0: Version sync only. Windows npm stays conda-scoped (unchanged); the Linux/WSL
REM   install_coding_tools.sh moved its npm tools to the nvm npm at ~/.local/bin/npm.
REM - v1.15.1: npm 11.17+ skips a package's own install/postinstall script in a global install
REM   unless the package is allow-listed, yet exits 0, so the installer printed SUCCESS on a
REM   broken tool. Every global npm install now passes --allow-scripts=<package name>, only
REM   when the conda npm is 11.17 or newer. oh-my-opencode detection now also accepts the
REM   "oh-my-openagent" plugin name it registers in opencode.json, which read as Not Installed.
REM   The addon's install command requires --gemini, so the flag builder passes --gemini=no again.
REM - v1.15.2: Linux/WSL install_coding_tools.sh: an existing Antigravity CLI is updated with its
REM   own agy update because the official install.sh never overwrites a binary, so the upgrade had
REM   been a no-op that reported success. That script also runs an installed npm tool once and
REM   reports a command that fails. This file: five PowerShell calls used a form whose argument
REM   never bound, which left the Claude Code Authenticode check inert; they now bind it.
REM - v1.16.0: OpenCode row moves to the 2.x npm package @opencode/cli (was opencode-ai).
REM   Both ship the opencode bin, so npm refuses to install one next to the other (EEXIST):
REM   opencode-ai is uninstalled before every @opencode/cli install or update (a no-op
REM   when it is not installed), and a failed uninstall stops the install.
REM   The oh-my-opencode addon now needs an opencode that actually runs (opencode --version),
REM   not only one on PATH.
REM - v1.17.0: New npm row for OmO (npm package omo-ai, command omo): a standalone coding
REM   agent from the author of oh-my-opencode, not an OpenCode plugin. It installs through
REM   the same npm path as the other npm tools (with the --allow-scripts flag). The package
REM   declares node >=24.0.0 and takes about 642 MB once installed. omo setup --yes (imports
REM   providers, MCP servers and skills from an OpenCode configuration) is left to the user.
REM   The oh-my-opencode addon row leaves the tool list: under OpenCode 2.x the plugin
REM   registers but adds nothing, and its own uninstall command no longer removes it (it
REM   cleans Codex state only), so the remove action could not work. Remove an existing
REM   install by hand: drop its entry from opencode.json, then npm uninstall -g oh-my-opencode.
REM - v1.19.0: MoAI-ADK v4 (Rust edition). The installer is fetched from
REM   https://adk.mo.ai.kr/install.ps1 (the old raw.githubusercontent.com .../main/install.ps1
REM   answers 404); release tags are now moai-adk-v<version> and the prefix is stripped.
REM   The v4 link folder %USERPROFILE%\.moai\path is probed when moai is not on PATH. The
REM   "older copy shadows the new one" prompt now renames the old moai.exe aside
REM   (.v3-backup-<stamp>) instead of deleting it. Upstream marks its Windows installer
REM   "not verified"; a warning says so. v3 projects move with `moai update` in the folder.
REM - v1.18.0: Windows installer is now conda-free (runs from PowerShell 5.1 or CMD). Node/npm
REM   are resolved from user/system installs while ignoring conda paths; Node.js LTS
REM   (OpenJS.NodeJS.LTS) is auto-installed/upgraded via winget when missing or below the minimum
REM   (22.9.0); jq (jqlang.jq) and gh (GitHub.cli) are now installed via winget instead of
REM   conda-forge; PATH is refreshed from the registry after winget installs; fixed PowerShell
REM   parameter binding and npm.cmd invocation.

REM Runtime flags (also configurable via env vars):
REM   --yes, -y       Non-interactive mode (auto-proceed with defaults)
REM   --debug         Enable verbose tracing and write a log file
REM   --log <path>    Write debug log to a specific file
REM   --color         Force-enable ANSI colors
REM   --no-color      Disable ANSI colors
REM   --no-prefetch   Skip latest-version prefetch (faster, fewer moving parts)
set "DEBUG=0"
set "AUTO_YES=0"
REM Default to color; if ANSI detection fails we fall back to no-color automatically.
set "NO_COLOR=0"
set "NO_PREFETCH=0"
set "LOGFILE="

if /I "%AGENTIC_DEBUG%"=="1" set "DEBUG=1"
if /I "%AGENTIC_YES%"=="1" set "AUTO_YES=1"
if /I "%AGENTIC_COLOR%"=="1" set "NO_COLOR=0"
if /I "%AGENTIC_NO_COLOR%"=="1" set "NO_COLOR=1"
if /I "%AGENTIC_NO_PREFETCH%"=="1" set "NO_PREFETCH=1"
if defined AGENTIC_LOGFILE set "LOGFILE=%AGENTIC_LOGFILE%"

call :parse_args %*
if "%DEBUG%"=="1" (
    if not defined LOGFILE set "LOGFILE=%TEMP%\agentic_installer_%RANDOM%.log"
    >"!LOGFILE!" echo [START] %DATE% %TIME% "%~f0" %*
)

REM ANSI color codes for Windows 10+
REM Use %ComSpec% (cmd.exe) explicitly since some conda envs shadow `cmd` on PATH.
set "ESC="
if not "%NO_COLOR%"=="1" (
    if not defined ComSpec set "ComSpec=%SystemRoot%\System32\cmd.exe"
    for /F %%a in ('echo prompt $E ^| "%ComSpec%"') do set "ESC=%%a"
)
REM If we failed to detect ESC, fall back to no-color to avoid printing raw "[36m" sequences.
if not defined ESC set "NO_COLOR=1"
if "%NO_COLOR%"=="1" (
    set "RED="
    set "GREEN="
    set "YELLOW="
    set "BLUE="
    set "CYAN="
    set "BOLD="
    set "NC="
) else (
    set "RED=%ESC%[31m"
    set "GREEN=%ESC%[32m"
    set "YELLOW=%ESC%[33m"
    set "BLUE=%ESC%[34m"
    set "CYAN=%ESC%[36m"
    set "BOLD=%ESC%[1m"
    set "NC=%ESC%[0m"
)
REM Minimum versions (npm has its own versioning, separate from Node.js)
REM Node.js 22.9.0+ is required for modern npm (npm 11.x)
REM npm 10+ is sufficient for most modern tools
set "MIN_NODEJS_VERSION=22.9.0"
set "MIN_NPM_VERSION=10.0.0"
set "STATE_DIR=%USERPROFILE%\.local\share\agentic-cli-installer"
set "MOAI_STATE_FILE=%STATE_DIR%\moai-adk.path"
set "CLAUDE_INSTALL_URL=https://claude.ai/install.cmd"
REM MoAI-ADK v4 (Rust edition) bootstrapper. The old raw.githubusercontent.com .../main/install.ps1
REM address is gone (404); the project serves its installer from its own site.
set "MOAI_INSTALL_URL=https://adk.mo.ai.kr/install.ps1"
set "ANTIGRAVITY_INSTALL_URL=https://antigravity.google/cli/install.cmd"
REM MoAI-ADK bootstrapper is fetched over TLS from GitHub; the MoAI-ADK installer
REM itself verifies the SHA-256 of the downloaded binary tarball against a hash in
REM its release metadata, so the bootstrapper same-origin hash check was removed in v1.11.0.

REM Tool list: name|manager|package|description
set TOOLS_COUNT=6
set "TOOL_1=claude-code|native|claude-code|Claude Code CLI"
set "TOOL_2=moai-adk|native|moai-adk|MoAI Agent Development Kit"
set "TOOL_3=@openai/codex|npm|@openai/codex|OpenAI Codex CLI"
set "TOOL_4=antigravity|native|antigravity|Antigravity CLI"
set "TOOL_5=@opencode/cli|npm|@opencode/cli|OpenCode CLI"
set "TOOL_6=omo-ai|npm|omo-ai|OmO AI coding agent"

REM Action states (constants are a reference key; comparisons below use literals): 0=skip, 1=install, 2=remove, 3=upgrade
set ACTION_SKIP=0
set ACTION_INSTALL=1
set ACTION_REMOVE=2
set ACTION_UPGRADE=3
set "OHMY_FLAGS=--no-tui"

REM Initialize tool data arrays
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    set "SEL_%%i=0"
    set "ACT_%%i=0"
    set "UPDATE_ONLY_%%i=0"
)

REM Cached version data to avoid repeated slow calls
set "UV_TOOL_LIST_READY=0"
set "UV_TOOL_LIST_CACHE="
set "NPM_LIST_JSON_READY=0"
set "NPM_LIST_JSON_CACHE="
set "NPM_ROOT_READY=0"
set "NPM_ROOT_CACHE="
set "NPM_ALLOW_SCRIPTS_READY=0"
set "NPM_ALLOW_SCRIPTS=0"
set "LATEST_CACHE_DIR="
set "INPUT_FAIL_COUNT=0"
set "STDIN_REDIRECTED=0"
for /f "delims=" %%a in ('powershell -NoProfile -Command "[Console]::IsInputRedirected" 2^>nul') do set "STDIN_REDIRECTED=%%a"
if /I "%STDIN_REDIRECTED%"=="True" set "STDIN_REDIRECTED=1"
if /I "%STDIN_REDIRECTED%"=="False" set "STDIN_REDIRECTED=0"

REM GitHub API rate limit tracking
set "GITHUB_RATE_LIMIT_REMAINING=60"
set "GITHUB_RATE_LIMIT_RESET=0"

REM Load tool definitions
set "NAME_1=Claude Code CLI"
set "MGR_1=native"
set "PKG_1=claude-code"
set "DESC_1=Claude Code CLI"
set "BIN_1=claude"
set "VERARG_1=--version"

set "NAME_2=MoAI Agent Development Kit"
set "MGR_2=native"
set "PKG_2=moai-adk"
set "DESC_2=MoAI Agent Development Kit"
set "BIN_2=moai"
set "VERARG_2=version"

set "NAME_3=OpenAI Codex CLI"
set "MGR_3=npm"
set "PKG_3=@openai/codex"
set "DESC_3=OpenAI Codex CLI"
set "BIN_3=codex"
set "VERARG_3=--version"

set "NAME_4=Antigravity CLI"
set "MGR_4=native"
set "PKG_4=antigravity"
set "DESC_4=Antigravity CLI"
set "BIN_4=agy"
set "VERARG_4=--version"

set "NAME_5=OpenCode CLI"
set "MGR_5=npm"
set "PKG_5=@opencode/cli"
set "DESC_5=OpenCode CLI"
set "BIN_5=opencode"
set "VERARG_5=--version"

set "NAME_6=OmO AI coding agent"
set "MGR_6=npm"
set "PKG_6=omo-ai"
set "DESC_6=OmO AI coding agent"
set "BIN_6=omo"
set "VERARG_6=--version"

REM ###############################################
REM MAIN EXECUTION
REM ###############################################

if "%DEBUG%"=="1" call :debug_env

call :dbg %BLUE%[STEP]%NC% resolve_npm_toolchain
call :resolve_npm_toolchain
if not errorlevel 1 (
    echo %BLUE%[INFO]%NC% Node.js/npm toolchain: %CYAN%!NODE_BIN!%NC% ^(%CYAN%!NPM_BIN!%NC%^)
) else (
    echo %YELLOW%[WARNING]%NC% Node.js/npm not found yet; npm-managed tools will require Node.js ^>= %MIN_NODEJS_VERSION%.
)

call :dbg %BLUE%[STEP]%NC% check_curl
call :check_curl
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    call :die "check_curl" "%RC%"
    exit /b %RC%
)

call :dbg %BLUE%[STEP]%NC% initialize_tools
call :initialize_tools
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    call :die "initialize_tools" "%RC%"
    exit /b %RC%
)

REM Non-interactive mode: skip menu and proceed with defaults
if "%AUTO_YES%"=="1" (
    echo %BLUE%[INFO]%NC% Non-interactive mode: using default selections
    call :check_selected
    if errorlevel 1 (
        echo %YELLOW%[WARNING]%NC% No tools selected by default ^(all tools up-to-date^). Nothing to do.
        exit /b 0
    )
    call :show_selected_tools
    echo.
    echo %GREEN%[SUCCESS]%NC% Auto-proceeding with selected tools...
    goto confirm_actions
)

:menu_loop
call :render_menu

echo.
echo %BOLD%Enter selection:%NC%
REM Robust input handling:
REM - If user presses Enter: treat it as "proceed".
REM - If STDIN is closed/EOF and redirected (common when piped input runs out): exit safely.
set "input="
set /p "input=> "
set "INPUT_RC=%errorlevel%"
if "%INPUT_RC%"=="1" (
    if "%STDIN_REDIRECTED%"=="1" (
        echo %YELLOW%[WARNING]%NC% Input stream closed. Exiting without changes.
        exit /b 0
    )
)

REM Strip leading/trailing spaces and optional surrounding quotes
if defined input (
    for /f "tokens=* delims= " %%a in ("!input!") do set "input=%%a"
    if "!input:~0,1!"=="\"" if not "!input:~1!"=="" if "!input:~-1!"=="\"" set "input=!input:~1,-1!"
    if "!input!"=="""" set "input="
)

REM Use the first token so trailing spaces don't break quit detection
set "first="
for /f "tokens=1" %%a in ("!input!") do set "first=%%a"
REM Handle empty/whitespace-only input (treat same as 'P' for proceed)
if not defined first (
    set "input=P"
    set "first=P"
)

REM Check for quit
if /I "!first!"=="Q" (
    echo %BLUE%[INFO]%NC% Exiting without changes.
    exit /b 0
)

REM Allow explicit proceed token (helps terminals that can't send an empty line).
if /I "!first!"=="P" (
    call :check_selected
    if errorlevel 1 goto menu_loop
    goto confirm_actions
)

REM Parse selection
call :parse_selection "%input%"
goto menu_loop

:confirm_actions
call :display_action_summary
call :confirm_removals
if errorlevel 1 exit /b 0

call :selection_requires_npm
set "RC=%errorlevel%"
if "%RC%"=="0" (
    call :dbg %BLUE%[STEP]%NC% ensure_npm_prerequisite
    call :ensure_npm_prerequisite
    set "RC=!errorlevel!"
    if not "!RC!"=="0" (
        call :die "ensure_npm_prerequisite" "!RC!"
        exit /b !RC!
    )
)

call :selection_requires_uv
set "RC=%errorlevel%"
if "%RC%"=="0" (
    call :dbg %BLUE%[STEP]%NC% ensure_uv_prerequisite
    call :ensure_uv_prerequisite
    set "RC=!errorlevel!"
    if not "!RC!"=="0" (
        call :die "ensure_uv_prerequisite" "!RC!"
        exit /b !RC!
    )
)

call :dbg_step "check_dependencies"
call :check_dependencies
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    call :die "check_dependencies" "%RC%"
    exit /b %RC%
)

call :run_installation_steps
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    echo.
    echo %RED%%BOLD%Installation completed with errors.%NC%
    if "%DEBUG%"=="1" echo %YELLOW%See log:%NC% %CYAN%"%LOGFILE%"%NC%
    exit /b %RC%
)
echo.
echo %GREEN%%BOLD%Installation complete!%NC%
echo.
exit /b 0

REM ###############################################
REM UTILITY FUNCTIONS
REM ###############################################

:parse_args
if "%~1"=="" exit /b 0
if /I "%~1"=="--yes" (
    set "AUTO_YES=1"
    shift
    goto parse_args
)
if /I "%~1"=="-y" (
    set "AUTO_YES=1"
    shift
    goto parse_args
)
if /I "%~1"=="--debug" (
    set "DEBUG=1"
    shift
    goto parse_args
)
if /I "%~1"=="--color" (
    set "NO_COLOR=0"
    shift
    goto parse_args
)
if /I "%~1"=="--no-color" (
    set "NO_COLOR=1"
    shift
    goto parse_args
)
if /I "%~1"=="--no-prefetch" (
    set "NO_PREFETCH=1"
    shift
    goto parse_args
)
if /I "%~1"=="--log" (
    if not "%~2"=="" set "LOGFILE=%~2"
    shift
    shift
    goto parse_args
)
shift
goto parse_args

:log
if "%~1"=="" (
    echo.
    if defined LOGFILE >>"%LOGFILE%" echo.
    exit /b 0
)
set "msg=%*"
echo !msg!
if defined LOGFILE >>"%LOGFILE%" echo [%DATE% %TIME%] !msg!
exit /b 0

:dbg
if "%DEBUG%"=="1" call :log %*
exit /b 0

:dbg_step
if "%DEBUG%"=="1" call :log %BLUE%[STEP]%NC% %~1
exit /b 0

:die
set "step=%~1"
set "rc=%~2"
call :log %RED%[ERROR]%NC% Failed in %step% ^(errorlevel=%rc%^).
if "%DEBUG%"=="1" call :log %YELLOW%Log:%NC% %CYAN%"%LOGFILE%"%NC%
exit /b %rc%

:debug_env
call :log %CYAN%%BOLD%Debug mode enabled%NC%
call :log   Script: %CYAN%"%~f0"%NC%
call :log   CWD:    %CYAN%"%CD%"%NC%
call :log   ComSpec:%CYAN% "%ComSpec%"%NC%
call :log   DEBUG=%CYAN%!DEBUG!%NC% NO_COLOR=%CYAN%!NO_COLOR!%NC% NO_PREFETCH=%CYAN%!NO_PREFETCH!%NC%
call :resolve_npm_toolchain
call :log   NODE_BIN=%CYAN%!NODE_BIN!%NC%
call :log   NPM_BIN=%CYAN%!NPM_BIN!%NC%
call :log   NPM_PREFIX=%CYAN%!NPM_PREFIX!%NC%
call :log
call :log %BLUE%[INFO]%NC% Executable resolution (where):
where cmd 1>>"%LOGFILE%" 2>&1
where cmd
where node 1>>"%LOGFILE%" 2>&1
where node
where npm 1>>"%LOGFILE%" 2>&1
where npm
where winget 1>>"%LOGFILE%" 2>&1
where winget
where uv 1>>"%LOGFILE%" 2>&1
where uv
where curl 1>>"%LOGFILE%" 2>&1
where curl
where powershell 1>>"%LOGFILE%" 2>&1
where powershell
call :log
exit /b 0

:is_conda_path
REM Returns 0 if the path belongs to a conda/mamba environment, 1 otherwise.
set "icp_cand=%~1"
if not defined icp_cand exit /b 1
set "icp_test=|!icp_cand!"

if defined CONDA_PREFIX (
    set "icp_cp=!CONDA_PREFIX!"
    if "!icp_cp:~-1!"=="\" set "icp_cp=!icp_cp:~0,-1!"
    if /I "!icp_cand!"=="!icp_cp!" exit /b 0
    for /f "delims=" %%C in ("|!icp_cp!\") do if /I not "!icp_test:%%C=!"=="!icp_test!" exit /b 0
)

if defined CONDA_EXE (
    for %%E in ("!CONDA_EXE!") do set "icp_cedir=%%~dpE"
    if defined icp_cedir (
        for %%D in ("!icp_cedir!..") do set "icp_ce=%%~fD"
        if defined icp_ce (
            if "!icp_ce:~-1!"=="\" set "icp_ce=!icp_ce:~0,-1!"
            if /I "!icp_cand!"=="!icp_ce!" exit /b 0
            for /f "delims=" %%C in ("|!icp_ce!\") do if /I not "!icp_test:%%C=!"=="!icp_test!" exit /b 0
        )
    )
)

if /I not "!icp_cand:\miniconda=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\anaconda=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\miniforge=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\mambaforge=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\micromamba=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\.conda\=!"=="!icp_cand!" exit /b 0
if /I not "!icp_cand:\condabin\=!"=="!icp_cand!" exit /b 0

set "icp_dir=%~dp1"
if not defined icp_dir exit /b 1
if exist "!icp_dir!conda-meta" exit /b 0
if exist "!icp_dir!..\conda-meta" exit /b 0
if exist "!icp_dir!..\..\conda-meta" exit /b 0
exit /b 1

:resolve_npm_toolchain
REM Pure-batch resolver for system/user Node.js and npm (filtering via :is_conda_path).
REM Sets NODE_BIN, NODE_DIR, NPM_PREFIX, and NPM_BIN, and idempotently prepends
REM NPM_PREFIX and NODE_DIR to session PATH so user-prefix npm wins over bundled npm.
REM Returns 0 when both NODE_BIN and NPM_BIN are resolved, 1 otherwise (leaving
REM NODE_BIN/NODE_DIR/NPM_PREFIX populated when Node.js was found without npm).
set "NODE_BIN="
set "NODE_DIR="
set "NPM_BIN="
set "NPM_PREFIX="

for /f "delims=" %%p in ('where node 2^>nul') do (
    if not defined NODE_BIN if /I "%%~xp"==".exe" (
        call :is_conda_path "%%p"
        if errorlevel 1 set "NODE_BIN=%%p"
    )
)
if not defined NODE_BIN if defined ProgramFiles if exist "!ProgramFiles!\nodejs\node.exe" set "NODE_BIN=!ProgramFiles!\nodejs\node.exe"
if not defined NODE_BIN if defined NVM_SYMLINK if exist "!NVM_SYMLINK!\node.exe" set "NODE_BIN=!NVM_SYMLINK!\node.exe"
if not defined NODE_BIN if defined LOCALAPPDATA if exist "!LOCALAPPDATA!\Programs\nodejs\node.exe" set "NODE_BIN=!LOCALAPPDATA!\Programs\nodejs\node.exe"

if not defined NODE_BIN exit /b 1

if defined NODE_BIN (
    for %%D in ("!NODE_BIN!") do set "NODE_DIR=%%~dpD"
    if "!NODE_DIR:~-1!"=="\" set "NODE_DIR=!NODE_DIR:~0,-1!"
)

if defined NPM_CONFIG_PREFIX (
    set "NPM_PREFIX=!NPM_CONFIG_PREFIX!"
) else if defined NODE_DIR (
    if defined NVM_SYMLINK (
        set "rnt_nvm=!NVM_SYMLINK!"
        if "!rnt_nvm:~-1!"=="\" set "rnt_nvm=!rnt_nvm:~0,-1!"
        if /I "!NODE_DIR!"=="!rnt_nvm!" set "NPM_PREFIX=!NODE_DIR!"
    )
    if not defined NPM_PREFIX if /I not "!NODE_DIR:fnm_multishells=!"=="!NODE_DIR!" set "NPM_PREFIX=!NODE_DIR!"
)
if not defined NPM_PREFIX if defined APPDATA set "NPM_PREFIX=!APPDATA!\npm"
if defined NPM_PREFIX if "!NPM_PREFIX:~-1!"=="\" set "NPM_PREFIX=!NPM_PREFIX:~0,-1!"

if defined NPM_PREFIX if exist "!NPM_PREFIX!\npm.cmd" set "NPM_BIN=!NPM_PREFIX!\npm.cmd"
if not defined NPM_BIN if defined NODE_DIR if exist "!NODE_DIR!\npm.cmd" set "NPM_BIN=!NODE_DIR!\npm.cmd"
if not defined NPM_BIN (
    for /f "delims=" %%p in ('where npm 2^>nul') do (
        if not defined NPM_BIN (
            set "rnt_ext=%%~xp"
            if /I "!rnt_ext!"==".cmd" (
                call :is_conda_path "%%p"
                if errorlevel 1 set "NPM_BIN=%%p"
            ) else if /I "!rnt_ext!"==".exe" (
                call :is_conda_path "%%p"
                if errorlevel 1 set "NPM_BIN=%%p"
            )
        )
    )
)

set "rnt_head="
if defined NPM_PREFIX if exist "!NPM_PREFIX!" set "rnt_head=!NPM_PREFIX!"
if defined NODE_DIR if exist "!NODE_DIR!" (
    if defined rnt_head (
        if /I not "!NODE_DIR!"=="!NPM_PREFIX!" set "rnt_head=!rnt_head!;!NODE_DIR!"
    ) else (
        set "rnt_head=!NODE_DIR!"
    )
)
if defined rnt_head (
    set "rnt_p=|!PATH!;"
    for /f "delims=" %%P in ("|!rnt_head!;") do if /I "!rnt_p:%%P=!"=="!rnt_p!" set "PATH=!rnt_head!;!PATH!"
)

if defined NODE_BIN if defined NPM_BIN exit /b 0
exit /b 1

:check_winget_available
call :dbg %BLUE%[DEBUG]%NC% enter check_winget_available
where winget >nul 2>nul
set "CWA_RC=!errorlevel!"
if not "!CWA_RC!"=="0" (
    call :dbg %BLUE%[DEBUG]%NC% winget not found on PATH ^(rc=!CWA_RC!^)
    exit /b 1
)
winget --version >nul 2>nul
set "CWA_RC=!errorlevel!"
if not "!CWA_RC!"=="0" (
    call :dbg %BLUE%[DEBUG]%NC% winget --version failed ^(rc=!CWA_RC!^)
    exit /b 1
)
exit /b 0

:winget_extra_flags
set "WG_EXTRA_FLAGS="
if not "!AUTO_YES!"=="1" exit /b 0
winget install --help 2>nul | findstr /C:"--disable-interactivity" >nul 2>nul
if "!errorlevel!"=="0" set "WG_EXTRA_FLAGS=--disable-interactivity"
exit /b 0

:refresh_path_from_registry
call :dbg %BLUE%[DEBUG]%NC% enter refresh_path_from_registry
set "rp_new="
for /f "delims=" %%P in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$seen = @{}; $out = New-Object System.Collections.Generic.List[string]; foreach ($src in @([Environment]::GetEnvironmentVariable('Path','Machine'), [Environment]::GetEnvironmentVariable('Path','User'), $env:PATH)) { if (-not $src) { continue }; foreach ($raw in ($src -split ';')) { $p = $raw.Replace([char]34,'').Replace([char]13,'').Replace([char]10,'').Trim(); if (-not $p) { continue }; $k = $p.TrimEnd('\'); if (-not $k) { $k = $p }; if (-not $seen.ContainsKey($k)) { $seen[$k] = $true; $out.Add($p) } } }; Write-Output ($out -join ';')" 2^>nul') do (
    if not defined rp_new set "rp_new=%%P"
)
if defined rp_new set "PATH=!rp_new!"
if not defined rp_new call :dbg %BLUE%[DEBUG]%NC% refresh_path_from_registry returned empty output; keeping current PATH
set "rp_head="
if defined NPM_PREFIX if exist "!NPM_PREFIX!" set "rp_head=!NPM_PREFIX!"
if defined NODE_DIR if exist "!NODE_DIR!" (
    if defined rp_head (
        if /I not "!NODE_DIR!"=="!NPM_PREFIX!" set "rp_head=!rp_head!;!NODE_DIR!"
    ) else (
        set "rp_head=!NODE_DIR!"
    )
)
if not defined rp_head exit /b 0
set "rp_p=|!PATH!;"
for /f "delims=" %%H in ("|!rp_head!;") do if /I "!rp_p:%%H=!"=="!rp_p!" set "PATH=!rp_head!;!PATH!"
exit /b 0

:winget_install_nodejs
call :dbg %BLUE%[DEBUG]%NC% enter winget_install_nodejs
set "WG_MANUAL_SHOWN=0"
call :check_winget_available
if not "!errorlevel!"=="0" (
    echo %YELLOW%[WARNING]%NC% winget is not available; cannot auto-install Node.js LTS.
    echo Please install or upgrade Node.js LTS ^(%MIN_NODEJS_VERSION% or newer^) and re-run this installer:
    echo   %CYAN%winget install --id OpenJS.NodeJS.LTS -e --source winget%NC%
    echo   or download from %CYAN%https://nodejs.org/%NC%
    set "WG_MANUAL_SHOWN=1"
    exit /b 1
)
call :winget_extra_flags
set "WG_OK=0"
set "WG_RC="
if defined NODE_VERSION (
    echo %BLUE%[INFO]%NC% Upgrading Node.js LTS via winget...
    echo %BLUE%[INFO]%NC% Note: Windows User Account Control ^(UAC^) may prompt for elevation.
    winget upgrade --id OpenJS.NodeJS.LTS -e --source winget --accept-package-agreements --accept-source-agreements !WG_EXTRA_FLAGS!
    set "WG_RC=!errorlevel!"
    call :dbg %BLUE%[DEBUG]%NC% winget upgrade OpenJS.NodeJS.LTS rc=!WG_RC!
    if "!WG_RC!"=="0" set "WG_OK=1"
)
if "!WG_OK!"=="0" (
    if defined NODE_VERSION echo %BLUE%[INFO]%NC% Falling back to winget install for OpenJS.NodeJS.LTS...
    if not defined NODE_VERSION (
        echo %BLUE%[INFO]%NC% Installing Node.js LTS via winget...
        echo %BLUE%[INFO]%NC% Note: Windows User Account Control ^(UAC^) may prompt for elevation.
    )
    winget install --id OpenJS.NodeJS.LTS -e --source winget --accept-package-agreements --accept-source-agreements !WG_EXTRA_FLAGS!
    set "WG_RC=!errorlevel!"
    call :dbg %BLUE%[DEBUG]%NC% winget install OpenJS.NodeJS.LTS rc=!WG_RC!
    if "!WG_RC!"=="0" set "WG_OK=1"
    if "!WG_RC!"=="-1978335189" set "WG_OK=1"
    if "!WG_RC!"=="-1978335135" set "WG_OK=1"
)
if not "!WG_OK!"=="1" (
    echo %RED%[ERROR]%NC% winget failed to install Node.js LTS ^(exit code !WG_RC!^).
    exit /b 1
)
set "NODE_BIN="
set "NODE_DIR="
set "NPM_BIN="
set "NPM_PREFIX="
call :refresh_path_from_registry
call :resolve_npm_toolchain
set "NODE_VERSION="
if defined NODE_BIN (
    for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" --version" 2^>nul') do (
        if not "%%v"=="" set "NODE_VERSION=%%v"
    )
)
if defined NODE_VERSION (
    if /I "!NODE_VERSION:~0,1!"=="v" set "NODE_VERSION=!NODE_VERSION:~1!"
)
if not defined NODE_VERSION (
    echo %RED%[ERROR]%NC% Node.js installation finished, but node.exe was not found on PATH.
    exit /b 1
)
set "AGENTIC_NODE_VER=!NODE_VERSION!"
powershell -NoProfile -Command "try { if ([version]$env:AGENTIC_NODE_VER -ge [version]'%MIN_NODEJS_VERSION%') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
if not "!errorlevel!"=="0" (
    echo %RED%[ERROR]%NC% Node.js !NODE_VERSION! is still below required %MIN_NODEJS_VERSION% after winget install.
    exit /b 1
)
echo %GREEN%[SUCCESS]%NC% Node.js !NODE_VERSION! installed via winget.
exit /b 0

:ensure_npm_prerequisite
call :dbg %BLUE%[DEBUG]%NC% enter ensure_npm_prerequisite
set "has_npm_tool=0"
set "NPM_VERSION="
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "MGR_CHECK=%%MGR_%%i%%"
    if /I "!MGR_CHECK!"=="npm" set "has_npm_tool=1"
    if /I "!MGR_CHECK!"=="addon" set "has_npm_tool=1"
)

call :dbg %BLUE%[DEBUG]%NC% has_npm_tool=!has_npm_tool!
if "!has_npm_tool!"=="0" exit /b 0

REM Resolve Node.js and verify minimum version first
call :resolve_npm_toolchain
set "NODE_VERSION="
if defined NODE_BIN (
    for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" --version" 2^>nul') do (
        if not "%%v"=="" set "NODE_VERSION=%%v"
    )
)
if defined NODE_VERSION (
    if /I "!NODE_VERSION:~0,1!"=="v" set "NODE_VERSION=!NODE_VERSION:~1!"
)
set "NEED_NODE_UPDATE=0"
if not defined NODE_VERSION (
    set "NEED_NODE_UPDATE=1"
) else (
    powershell -NoProfile -Command "try { if ([version]'!NODE_VERSION!' -ge [version]'%MIN_NODEJS_VERSION%') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
    if errorlevel 1 set "NEED_NODE_UPDATE=1"
)
if "!NEED_NODE_UPDATE!"=="1" (
    if defined NODE_VERSION (
        echo %YELLOW%[WARNING]%NC% Node.js !NODE_VERSION! is below required %MIN_NODEJS_VERSION%. Attempting to upgrade via winget...
    ) else (
        echo %YELLOW%[WARNING]%NC% Node.js ^>= %MIN_NODEJS_VERSION% not found. Attempting to install Node.js LTS via winget...
    )
    set "WG_MANUAL_SHOWN=0"
    call :winget_install_nodejs
    if not "!errorlevel!"=="0" (
        if not "!WG_MANUAL_SHOWN!"=="1" (
            if defined NODE_VERSION (
                echo %RED%[ERROR]%NC% Node.js !NODE_VERSION! is below required %MIN_NODEJS_VERSION%.
            ) else (
                echo %RED%[ERROR]%NC% Node.js ^>= %MIN_NODEJS_VERSION% not found.
            )
            echo Please install or upgrade Node.js LTS ^(%MIN_NODEJS_VERSION% or newer^) and re-run this installer:
            echo   %CYAN%winget install --id OpenJS.NodeJS.LTS -e --source winget%NC%
            echo   or download from %CYAN%https://nodejs.org/%NC%
        )
        exit /b 1
    )
)
echo %BLUE%[INFO]%NC% Node.js ready ^(!NODE_VERSION!^)

if not defined NPM_BIN (
    echo %YELLOW%[WARNING]%NC% npm is missing for Node.js !NODE_VERSION!. Bootstrapping npm from registry.npmjs.org...
    call :bootstrap_npm_from_registry
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% Failed to bootstrap npm.
        exit /b 1
    )
    call :resolve_npm_toolchain
)
if not defined NPM_BIN (
    echo %RED%[ERROR]%NC% npm bootstrap completed but npm is still not available.
    exit /b 1
)

call :dbg %BLUE%[DEBUG]%NC% querying npm --version
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" --version" 2^>nul') do (
    if not "%%v"=="" set "NPM_VERSION=%%v"
)

call :dbg %BLUE%[DEBUG]%NC% NPM_VERSION=!NPM_VERSION!
if not defined NPM_VERSION (
    echo %YELLOW%[WARNING]%NC% npm exists but does not run ^(broken node/npm pairing^). Bootstrapping npm...
    call :bootstrap_npm_from_registry
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% Unable to determine npm version.
        exit /b 1
    )
    call :resolve_npm_toolchain
    for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" --version" 2^>nul') do (
        if not "%%v"=="" set "NPM_VERSION=%%v"
    )
)
if not defined NPM_VERSION (
    echo %RED%[ERROR]%NC% Unable to determine npm version.
    exit /b 1
)

REM Use delayed expansion for version comparison
set "AGENTIC_NPM_VER=!NPM_VERSION!"
powershell -NoProfile -Command "try { if ([version]$env:AGENTIC_NPM_VER -ge [version]'%MIN_NPM_VERSION%') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
if errorlevel 1 (
    echo %YELLOW%[WARNING]%NC% npm version !NPM_VERSION! is below required %MIN_NPM_VERSION%.
    echo Updating npm...
    REM Pin to a version this node can run. The latest tag may resolve to a
    REM release whose engines.node excludes this node, and this is the
    REM prerequisite chain: a failure here blocks every npm-managed tool.
    call :npm_install_target "" NPM_TARGET
    call "!NPM_BIN!" install -g npm@!NPM_TARGET!
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% npm update failed. Please run: npm install -g npm@!NPM_TARGET!
        exit /b 1
    )
    call :resolve_npm_toolchain
    set "NPM_ALLOW_SCRIPTS_READY=0"
    set "NPM_VERSION="
    for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" --version" 2^>nul') do (
        if not "%%v"=="" set "NPM_VERSION=%%v"
    )
    set "AGENTIC_NPM_VER=!NPM_VERSION!"
    powershell -NoProfile -Command "try { if ([version]$env:AGENTIC_NPM_VER -ge [version]'%MIN_NPM_VERSION%') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% npm update completed but version is still insufficient: !NPM_VERSION!
        exit /b 1
    )
    echo %GREEN%[SUCCESS]%NC% npm updated to !NPM_VERSION!
    exit /b 0
) else (
    echo %BLUE%[INFO]%NC% npm version !NPM_VERSION! detected. Minimum required: %MIN_NPM_VERSION%.
)
exit /b 0

:bootstrap_npm_from_registry
REM Manual npm (re)install when Node.js is current but npm is missing or broken:
REM download the official npm tarball and let NODE_BIN install it into NPM_PREFIX
REM (automates the manual "update node first, then install npm" recovery).
if not defined NODE_BIN call :resolve_npm_toolchain
if not defined NODE_BIN (
    echo %RED%[ERROR]%NC% Cannot bootstrap npm: node.exe not found.
    exit /b 1
)
if not defined NPM_PREFIX set "NPM_PREFIX=%APPDATA%\npm"
if not exist "!NPM_PREFIX!" mkdir "!NPM_PREFIX!" >nul 2>nul
REM Pick the newest npm this very node can run. The install below uses
REM --force, so an EBADENGINE mismatch is not merely refused: a partial forced
REM install can leave the toolchain without a working npm, i.e. the repair
REM path would break what it was invoked to fix.
set "NPM_BOOT_VER="
set "NPM_BOOT_NODEVER="
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" --version" 2^>nul') do set "NPM_BOOT_NODEVER=%%v"
call :get_npm_installable_version "!NPM_BOOT_NODEVER!" NPM_BOOT_VER
if not defined NPM_BOOT_VER (
    echo %RED%[ERROR]%NC% Could not determine an installable npm version from registry.npmjs.org.
    exit /b 1
)
set "NPM_BOOT_TMP=%TEMP%\npm-bootstrap-%RANDOM%%RANDOM%"
mkdir "%NPM_BOOT_TMP%" >nul 2>nul
if not exist "%NPM_BOOT_TMP%" (
    echo %RED%[ERROR]%NC% Failed to create a temporary directory for the npm bootstrap.
    exit /b 1
)
echo %BLUE%[INFO]%NC% Downloading npm !NPM_BOOT_VER! from registry.npmjs.org...
curl -fsSL --proto "=https" --tlsv1.2 "https://registry.npmjs.org/npm/-/npm-!NPM_BOOT_VER!.tgz" -o "%NPM_BOOT_TMP%\npm.tgz"
if errorlevel 1 (
    echo %RED%[ERROR]%NC% Failed to download the npm !NPM_BOOT_VER! tarball.
    rmdir /s /q "%NPM_BOOT_TMP%" >nul 2>nul
    exit /b 1
)
tar -xzf "%NPM_BOOT_TMP%\npm.tgz" -C "%NPM_BOOT_TMP%"
if errorlevel 1 (
    echo %RED%[ERROR]%NC% Failed to extract the npm tarball.
    rmdir /s /q "%NPM_BOOT_TMP%" >nul 2>nul
    exit /b 1
)
REM Install npm into the user-writable NPM_PREFIX; --force overwrites remnants
REM of a broken npm without requiring elevation.
call "!NODE_BIN!" "%NPM_BOOT_TMP%\package\bin\npm-cli.js" install -g --prefix "!NPM_PREFIX!" --force npm@!NPM_BOOT_VER!
if errorlevel 1 (
    echo %RED%[ERROR]%NC% Node.js failed to install npm !NPM_BOOT_VER! into !NPM_PREFIX!.
    rmdir /s /q "%NPM_BOOT_TMP%" >nul 2>nul
    exit /b 1
)
rmdir /s /q "%NPM_BOOT_TMP%" >nul 2>nul
exit /b 0

:ensure_uv_prerequisite
call :dbg %BLUE%[DEBUG]%NC% enter ensure_uv_prerequisite
call :dbg %BLUE%[DEBUG]%NC% checking `where uv`
where uv >nul 2>nul
if errorlevel 1 (
    echo %RED%[ERROR]%NC% uv is not installed but required for uv-managed tools.
    echo Install uv with winget or PowerShell:
    echo   %CYAN%winget install --id astral-sh.uv -e --source winget%NC%
    echo   %CYAN%powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"%NC%
    exit /b 1
)
exit /b 0

:check_curl
where curl >nul 2>nul
if errorlevel 1 (
    echo %RED%[ERROR]%NC% curl is required but not installed.
    echo Install curl or use Windows 10+
    exit /b 1
)
exit /b 0

:verify_file_sha256
set "verify_file=%~1"
set "verify_expected=%~2"
set "verify_actual="
set "AGENTIC_VERIFY_FILE=%verify_file%"
REM Sanitize file path for PowerShell by removing special characters that could cause injection
set "AGENTIC_VERIFY_FILE=%AGENTIC_VERIFY_FILE:"=%"
for /f "delims=" %%h in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $path = $env:AGENTIC_VERIFY_FILE; if (Test-Path -LiteralPath $path) { (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLower() }" 2^>nul') do set "verify_actual=%%h"
set "AGENTIC_VERIFY_FILE="
if not defined verify_actual (
    echo %RED%[ERROR]%NC% Unable to compute installer SHA-256 hash
    exit /b 1
)
if /I not "%verify_actual%"=="%verify_expected%" (
    echo %RED%[ERROR]%NC% Installer checksum mismatch.
    echo Expected: %verify_expected%
    echo Actual:   %verify_actual%
    exit /b 1
)
exit /b 0

:find_moai_binary
set "outvar=%~1"
set "%outvar%="
set "MOAI_BIN_PATH="
for /f "delims=" %%p in ('where moai 2^>nul') do (
    if not defined MOAI_BIN_PATH set "MOAI_BIN_PATH=%%p"
)
if not defined MOAI_BIN_PATH if defined MOAI_INSTALL_DIR (
    if exist "%MOAI_INSTALL_DIR%\moai.exe" set "MOAI_BIN_PATH=%MOAI_INSTALL_DIR%\moai.exe"
)
if not defined MOAI_BIN_PATH (
    if exist "%USERPROFILE%\.moai\path\moai.exe" set "MOAI_BIN_PATH=%USERPROFILE%\.moai\path\moai.exe"
)
if not defined MOAI_BIN_PATH (
    if exist "%LOCALAPPDATA%\Programs\moai\moai.exe" set "MOAI_BIN_PATH=%LOCALAPPDATA%\Programs\moai\moai.exe"
)
if not defined MOAI_BIN_PATH if exist "%MOAI_STATE_FILE%" (
    set /p MOAI_BIN_PATH=<"%MOAI_STATE_FILE%"
)
if defined MOAI_BIN_PATH if not exist "%MOAI_BIN_PATH%" set "MOAI_BIN_PATH="
if defined MOAI_BIN_PATH set "%outvar%=%MOAI_BIN_PATH%"
exit /b 0

:record_moai_install_path
call :find_moai_binary MOAI_BIN_PATH
if not defined MOAI_BIN_PATH exit /b 1
if not exist "%STATE_DIR%" mkdir "%STATE_DIR%" >nul 2>nul
if not exist "%STATE_DIR%" exit /b 1
>"%MOAI_STATE_FILE%" echo %MOAI_BIN_PATH%
if errorlevel 1 exit /b 1
exit /b 0

:confirm_insecure_download
REM %~1 = human-readable tool name. Returns 0 if the user consents to an
REM insecure (curl -k, certificate verification DISABLED) retry, else 1.
REM Default is N, so a closed/redirected stdin aborts (fails safe).
echo.
echo   %YELLOW%[WARNING]%NC% Secure download of %~1 failed ^(certificate/revocation check^).
echo   %YELLOW%[WARNING]%NC% Retrying with certificate verification DISABLED ^(curl -k^) would
echo   %YELLOW%[WARNING]%NC% expose this download to man-in-the-middle tampering.
set "INSECURE_OK=N"
set /p "INSECURE_OK=  Proceed with INSECURE download anyway? [y/N]: "
if /I "!INSECURE_OK!"=="y" exit /b 0
if /I "!INSECURE_OK!"=="yes" exit /b 0
echo   %RED%[ERROR]%NC% Insecure download declined; aborting for safety.
exit /b 1

:download_claude_installer
set "outfile=%~1"
REM Download Claude Code installer from official Anthropic source over HTTPS
curl -fsSL --ssl-no-revoke "%CLAUDE_INSTALL_URL%" -o "%outfile%"
if errorlevel 1 (
    call :confirm_insecure_download "Claude Code installer"
    if errorlevel 1 exit /b 1
    curl -fsSL -k "%CLAUDE_INSTALL_URL%" -o "%outfile%"
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% Failed to download Claude Code installer
        exit /b 1
    )
)
REM Note: Anthropic does not publish checksums for install.cmd; HTTPS provides transport integrity
exit /b 0

:best_effort_verify_claude_signature
set "sig_path=%~1"
if "%sig_path%"=="" exit /b 0
if not exist "%sig_path%" exit /b 0

set "SIG_STATUS="
set "SIG_SUBJECT="
set "AGENTIC_SIG_PATH=%sig_path%"
for /f "delims=" %%s in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $p = $env:AGENTIC_SIG_PATH; if ($p -and (Test-Path -LiteralPath $p)) { $sig = Get-AuthenticodeSignature -LiteralPath $p; if ($sig) { $sig.Status } }" 2^>nul') do (
    if not "%%s"=="" if not defined SIG_STATUS set "SIG_STATUS=%%s"
)
for /f "delims=" %%s in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $p = $env:AGENTIC_SIG_PATH; if ($p -and (Test-Path -LiteralPath $p)) { $sig = Get-AuthenticodeSignature -LiteralPath $p; if ($sig -and $sig.SignerCertificate) { $sig.SignerCertificate.Subject } }" 2^>nul') do (
    if not "%%s"=="" if not defined SIG_SUBJECT set "SIG_SUBJECT=%%s"
)
set "AGENTIC_SIG_PATH="

REM Gate: HashMismatch (binary modified after signing = tampering) blocks the
REM install (exit /b 1). Valid passes. Other non-Valid statuses (NotSigned,
REM NotTrusted, UnknownError) warn only -- Anthropic may ship unsigned and
REM corporate trust stores can yield NotTrusted, so those must not fail installs.
if /I "%SIG_STATUS%"=="Valid" (
    echo   %GREEN%[SUCCESS]%NC% Claude Code binary signature: Valid
    exit /b 0
)
if /I "%SIG_STATUS%"=="HashMismatch" (
    echo   %RED%[ERROR]%NC% Claude Code binary FAILED Authenticode integrity ^(HashMismatch^).
    echo   %RED%[ERROR]%NC% The binary does not match its signature and may be tampered with.
    if defined SIG_SUBJECT echo   %RED%[ERROR]%NC% Signer: %SIG_SUBJECT%
    exit /b 1
)
if defined SIG_STATUS (
    echo   %YELLOW%[WARNING]%NC% Claude Code binary signature status: %SIG_STATUS%
) else (
    echo   %YELLOW%[WARNING]%NC% Claude Code binary signature could not be verified
)
if defined SIG_SUBJECT echo   %YELLOW%[WARNING]%NC% Signer: %SIG_SUBJECT%
exit /b 0

:run_moai_installer
REM Download and run the MoAI-ADK v4 installer from the project's site.
REM Upstream marks its Windows installer as not yet verified on Windows, and it never
REM edits PATH: v4 is linked into %USERPROFILE%\.moai\path unless --install-dir is given.
echo %YELLOW%[WARNING]%NC% The MoAI-ADK v4 Windows installer is marked "not verified" upstream.
echo %BLUE%[INFO]%NC% It never edits PATH; add %USERPROFILE%\.moai\path to PATH to run moai from any folder.
set "moai_tmp=%TEMP%\moai_install_%RANDOM%.ps1"
curl -fsSL --ssl-no-revoke "%MOAI_INSTALL_URL%" -o "%moai_tmp%"
if errorlevel 1 (
    call :confirm_insecure_download "MoAI-ADK installer"
    if errorlevel 1 exit /b 1
    curl -fsSL -k "%MOAI_INSTALL_URL%" -o "%moai_tmp%"
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% Failed to download MoAI-ADK installer
        exit /b 1
    )
)
REM Secure the temporary file
attrib +R "%moai_tmp%" >nul 2>nul
REM Integrity comes from TLS to GitHub; the MoAI-ADK installer verifies its own
REM binary tarball against a hash committed to its release metadata.
set "AGENTIC_MOAI_INSTALLER=%moai_tmp%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; & $env:AGENTIC_MOAI_INSTALLER"
set "AGENTIC_MOAI_INSTALLER="
set "RC=%errorlevel%"
attrib -R "%moai_tmp%" >nul 2>nul
del "%moai_tmp%" >nul 2>nul
if not "%RC%"=="0" (
    echo %RED%[ERROR]%NC% Failed to run MoAI-ADK installer
    exit /b %RC%
)
exit /b 0

:check_selected
set count=0
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "sel=%%ACT_%%i%%"
    call set "sel=%%sel%%"
    if "!sel!" neq "0" set /a count+=1
)
if !count!==0 (
    echo %YELLOW%[WARNING]%NC% No tools selected. Please select at least one tool or press Q to quit.
    pause
    exit /b 1
)
if !count! EQU 1 (
    echo %GREEN%[SUCCESS]%NC% Starting installation/upgrade of 1 tool...
) else (
    echo %GREEN%[SUCCESS]%NC% Starting installation/upgrade of !count! tools...
)
exit /b 0

:selection_requires_npm
set "needs_npm=0"
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if not "!act!"=="0" (
        call set "mgr=%%MGR_%%i%%"
        call set "mgr=%%mgr%%"
        if /I "!mgr!"=="npm" set "needs_npm=1"
        if /I "!mgr!"=="npm-self" set "needs_npm=1"
        if /I "!mgr!"=="addon" set "needs_npm=1"
    )
)
if "%needs_npm%"=="1" exit /b 0
exit /b 1

:selection_requires_uv
set "needs_uv=0"
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if not "!act!"=="0" (
        call set "mgr=%%MGR_%%i%%"
        call set "mgr=%%mgr%%"
        if /I "!mgr!"=="uv" set "needs_uv=1"
    )
)
if "%needs_uv%"=="1" exit /b 0
exit /b 1

:print_sep
REM ASCII separator to avoid mojibake in different Windows code pages.
set "sep=--------------------------------------------------------------------------------"
echo %CYAN%!sep!%NC%
exit /b 0

:print_banner_sep
REM Slightly heavier separator for section banners (ASCII-only).
set "sep================================================================================="
echo %CYAN%!sep!%NC%
exit /b 0

:pad_right
set "text=%~1"
set "width=%~2"
set "outvar=%~3"
set "spaces=                                                                                "
set "text=!text!!spaces!"
set "%outvar%=!text:~0,%width%!"
exit /b 0

:get_semver_from_command
set "bin=%~1"
set "verarg=%~2"
set "outvar=%~3"
set "%outvar%="
if "%bin%"=="" exit /b 0
if "%verarg%"=="" set "verarg=--version"
call :dbg %BLUE%[DEBUG]%NC% get_semver_from_command bin="%bin%" verarg="%verarg%"
set "semver="
REM Run under cmd.exe (so .cmd shims work) and extract the first x.y.z from combined stdout/stderr.
REM Inline PowerShell via encoded command to avoid quoting issues or extra files.
REM The encoded PowerShell script extracts semantic version numbers (x.y.z format) from command output.
REM Decoded: It uses regex pattern '(?<!\d)(\d+\.\d+\.\d+(?:(?:-\w+)+)?)?' to find version strings.
REM Encoding is necessary because cmd.exe has complex parsing rules for special characters in code.
set "SEMVER_B64=JAB0AGUAeAB0ACAAPQAgAFsAQwBvAG4AcwBvAGwAZQBdADoAOgBJAG4ALgBSAGUAYQBkAFQAbwBFAG4AZAAoACkAOwAKAGkAZgAgACgALQBuAG8AdAAgACQAdABlAHgAdAApACAAewAgAHIAZQB0AHUAcgBuACAAfQAKACQAcABhAHQAdABlAHIAbgBzACAAPQAgAEAAKAAnACgAPwA8ACEAXABkACkAKABcAGQAKwBcAC4AXABkACsAXAAuAFwAZAArACgAPwA6AC0AWwAwAC0AOQBBAC0AWgBhAC0AegBcAC4ALQBdACsAKQA/ACkAJwAsACcAKAA/ADwAIQBcAGQAKQAoAFwAZAArAFwALgBcAGQAKwAoAD8AOgAtAFsAMAAtADkAQQAtAFoAYQAtAHoAXAAuAC0AXQArACkAPwApACcAKQAKAGYAbwByAGUAYQBjAGgAIAAoACQAcABhAHQAIABpAG4AIAAkAHAAYQB0AHQAZQByAG4AcwApACAAewAKACAAIAAkAG0AIAA9ACAAWwByAGUAZwBlAHgAXQA6ADoATQBhAHQAYwBoACgAJAB0AGUAeAB0ACwAIAAkAHAAYQB0ACkACgAgACAAaQBmACAAKAAkAG0ALgBTAHUAYwBjAGUAcwBzACkAIAB7ACAAVwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAkAG0ALgBHAHIAbwB1AHAAcwBbADEAXQAuAFYAYQBsAHUAZQA7ACAAYgByAGUAYQBrACAAfQAKAH0ACgA="
for /f "delims=" %%v in ('%ComSpec% /d /c ""%bin%" %verarg% 2^>^&1" ^| powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand "%SEMVER_B64%"') do (
    if not "%%v"=="" if not defined semver set "semver=%%v"
)
if "%DEBUG%"=="1" if not defined semver (
    call :dbg %YELLOW%[DEBUG]%NC% get_semver_from_command raw output:
    %ComSpec% /d /c ""%bin%" %verarg% 2^>^&1"
)
if defined semver set "%outvar%=%semver%"
if not defined %outvar% call :dbg %YELLOW%[DEBUG]%NC% get_semver_from_command no semver extracted
exit /b 0

REM ###############################################
REM VERSION QUERY FUNCTIONS
REM ###############################################

:get_installed_uv_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
where uv >nul 2>nul
if errorlevel 1 exit /b 0

if "%UV_TOOL_LIST_READY%"=="0" (
    if not defined UV_TOOL_LIST_CACHE set "UV_TOOL_LIST_CACHE=%TEMP%\uv_tool_list_%RANDOM%.tmp"
    uv tool list >"!UV_TOOL_LIST_CACHE!" 2>nul
    set "UV_TOOL_LIST_READY=1"
)

REM Method 1: Exact match with word boundary
for /f "tokens=*" %%v in ('findstr /R /C:"%pkg% " "%UV_TOOL_LIST_CACHE%" 2^>nul') do (
    for /f "tokens=2" %%a in ("%%v") do (
        if not defined %outvar% set "%outvar%=%%a"
    )
)

REM Method 2: Substring match if method 1 failed
if not defined %outvar% (
    for /f "tokens=*" %%v in ('findstr /I "%pkg%" "%UV_TOOL_LIST_CACHE%" 2^>nul') do (
        for /f "tokens=2" %%a in ("%%v") do (
            if not defined %outvar% set "%outvar%=%%a"
        )
    )
)

REM Method 3: Simple grep as last resort
if not defined %outvar% (
    for /f "usebackq tokens=*" %%v in ("%UV_TOOL_LIST_CACHE%") do (
        for /f "tokens=1,2" %%a in ("%%v") do (
            if /I "%%a"=="%pkg%" if not defined %outvar% set "%outvar%=%%b"
        )
    )
)

REM Remove 'v' prefix
if defined %outvar% (
    set "val=!%outvar%!"
    if "!val:~0,1!"=="v" set "%outvar%=!val:~1!"
)
exit /b 0

:get_installed_npm_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
call :resolve_npm_toolchain
if errorlevel 1 exit /b 0

if "%NPM_LIST_JSON_READY%"=="0" (
    if not defined NPM_LIST_JSON_CACHE set "NPM_LIST_JSON_CACHE=%TEMP%\npm_list_%RANDOM%.json"
    call "!NPM_BIN!" list -g --depth=0 --json >"!NPM_LIST_JSON_CACHE!" 2>nul
    set "NPM_LIST_JSON_READY=1"
)

REM SAFE: Use environment variables instead of argument interpolation so paths with spaces work
REM Also validate JSON file size before processing (max 10MB)
set "MAX_JSON_SIZE=10485760"
set "AGENTIC_NPM_JSON=!NPM_LIST_JSON_CACHE!"
set "AGENTIC_NPM_PKG=!pkg!"
for /f "delims=" %%f in ('powershell -NoProfile -Command "if ($env:AGENTIC_NPM_JSON -and (Test-Path -LiteralPath $env:AGENTIC_NPM_JSON)) { (Get-Item -LiteralPath $env:AGENTIC_NPM_JSON).Length }" 2^>nul') do set "json_size=%%f"
if defined json_size if !json_size! GTR %MAX_JSON_SIZE% (
    call :dbg %YELLOW%[WARNING]%NC% npm list JSON too large: !json_size! bytes; skipping
    set "AGENTIC_NPM_JSON="
    set "AGENTIC_NPM_PKG="
    exit /b 0
)

for /f "delims=" %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $jsonPath = $env:AGENTIC_NPM_JSON; $pkg = $env:AGENTIC_NPM_PKG; if ($jsonPath -and $pkg -and (Test-Path -LiteralPath $jsonPath)) { $jsonText = Get-Content -LiteralPath $jsonPath -Raw; if ($jsonText) { $json = ConvertFrom-Json -InputObject $jsonText; if ($json -and $json.dependencies) { $dep = $json.dependencies.$pkg; if ($dep -and $dep.version) { Write-Output $dep.version } } } }" 2^>nul') do (
    if not "%%v"=="" set "%outvar%=%%v"
)
set "AGENTIC_NPM_JSON="
set "AGENTIC_NPM_PKG="
exit /b 0

REM ###############################################
REM ADDON VERSION DETECTION (OpenCode addons)
REM ###############################################

:find_opencode_config
set "OPENCODE_CONFIG="
if exist "%USERPROFILE%\.config\opencode\opencode.json" set "OPENCODE_CONFIG=%USERPROFILE%\.config\opencode\opencode.json"
if not defined OPENCODE_CONFIG if defined APPDATA if exist "%APPDATA%\opencode\opencode.json" set "OPENCODE_CONFIG=%APPDATA%\opencode\opencode.json"
if not defined OPENCODE_CONFIG if defined LOCALAPPDATA if exist "%LOCALAPPDATA%\opencode\opencode.json" set "OPENCODE_CONFIG=%LOCALAPPDATA%\opencode\opencode.json"
exit /b 0

:get_oh_my_opencode_plugin_spec
set "outvar=%~1"
set "%outvar%="
call :find_opencode_config
if not defined OPENCODE_CONFIG exit /b 0

REM Try PowerShell first for proper JSON parsing
set "AGENTIC_OC_CONFIG=%OPENCODE_CONFIG%"
for /f "delims=" %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $p = $env:AGENTIC_OC_CONFIG; if ($p -and (Test-Path -LiteralPath $p)) { $j = Get-Content -LiteralPath $p -Raw | ConvertFrom-Json; $arr = $j.plugin; if ($arr) { foreach($x in $arr) { if ($x -like 'oh-my-opencode*' -or $x -like 'oh-my-openagent*') { Write-Output $x; break } } } } } catch { }" 2^>nul') do (
    if not "%%v"=="" if not defined %outvar% set "%outvar%=%%v"
)
set "AGENTIC_OC_CONFIG="

REM Fallback: Use findstr for simple text search if PowerShell failed
if not defined %outvar% (
    findstr /C:"oh-my-opencode" /C:"oh-my-openagent" "%OPENCODE_CONFIG%" >nul 2>nul
    if not errorlevel 1 set "%outvar%=oh-my-opencode@latest"
)
exit /b 0

:get_installed_addon_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="

if /I not "%pkg%"=="oh-my-opencode" exit /b 0

set "PLUGIN_SPEC="
set "PINNED_VER="
call :get_oh_my_opencode_plugin_spec PLUGIN_SPEC
if not defined PLUGIN_SPEC exit /b 0

REM If the plugin spec includes an explicit version (oh-my-opencode@x.y.z), prefer that.
set "PLUGIN_VER="
set "AGENTIC_PLUGIN_SPEC=%PLUGIN_SPEC%"
for /f "delims=" %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$s = $env:AGENTIC_PLUGIN_SPEC; if ($s -match '^(?:oh-my-opencode|oh-my-openagent)@(.+)$') { $Matches[1] }" 2^>nul') do (
    if not "%%v"=="" if not defined PLUGIN_VER set "PLUGIN_VER=%%v"
)
set "AGENTIC_PLUGIN_SPEC="
if defined PLUGIN_VER (
    set "PINNED_VER=%PLUGIN_VER%"
)

REM Prefer actual npm global installed version.
call :get_installed_npm_version "oh-my-opencode" %outvar%

REM Fallback: OpenCode cache state for resolved installed version.
if not defined %outvar% (
    set "CACHE_ROOT="
    if defined XDG_CACHE_HOME if exist "%XDG_CACHE_HOME%\opencode" set "CACHE_ROOT=%XDG_CACHE_HOME%\opencode"
    if not defined CACHE_ROOT if defined LOCALAPPDATA if exist "%LOCALAPPDATA%\opencode" set "CACHE_ROOT=%LOCALAPPDATA%\opencode"
    if not defined CACHE_ROOT if exist "%USERPROFILE%\.cache\opencode" set "CACHE_ROOT=%USERPROFILE%\.cache\opencode"
    if not defined CACHE_ROOT if defined APPDATA if exist "%APPDATA%\opencode" set "CACHE_ROOT=%APPDATA%\opencode"

    if defined CACHE_ROOT (
        set "CACHE_PKG_JSON=%CACHE_ROOT%\package.json"
        set "CACHE_MOD_PKG=%CACHE_ROOT%\node_modules\oh-my-opencode\package.json"
        if exist "!CACHE_PKG_JSON!" (
            set "AGENTIC_ADDON_JSON=!CACHE_PKG_JSON!"
            set "AGENTIC_ADDON_PKG=oh-my-opencode"
            for /f "delims=" %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $p = $env:AGENTIC_ADDON_JSON; $pkg = $env:AGENTIC_ADDON_PKG; if ($p -and $pkg -and (Test-Path -LiteralPath $p)) { $j = Get-Content -LiteralPath $p -Raw | ConvertFrom-Json; if ($j -and $j.dependencies) { $dep = $j.dependencies.$pkg; if ($dep) { $dep } } }" 2^>nul') do (
                if not "%%v"=="" if not defined %outvar% set "%outvar%=%%v"
            )
            set "AGENTIC_ADDON_JSON="
            set "AGENTIC_ADDON_PKG="
        )
        if not defined %outvar% if exist "!CACHE_MOD_PKG!" (
            set "AGENTIC_ADDON_JSON=!CACHE_MOD_PKG!"
            for /f "delims=" %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='SilentlyContinue'; $p = $env:AGENTIC_ADDON_JSON; if ($p -and (Test-Path -LiteralPath $p)) { $j = Get-Content -LiteralPath $p -Raw | ConvertFrom-Json; if ($j -and $j.version) { $j.version } }" 2^>nul') do (
                if not "%%v"=="" if not defined %outvar% set "%outvar%=%%v"
            )
            set "AGENTIC_ADDON_JSON="
        )
    )
)

REM If config pins a version and we couldn't resolve an installed version, use the pinned value.
if not defined %outvar% (
    if defined PINNED_VER (
        if /I not "!PINNED_VER!"=="latest" set "%outvar%=!PINNED_VER!"
    )
)

if not defined %outvar% set "%outvar%=Unknown"
exit /b 0

:get_latest_pypi_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
set "tmpfile=%TEMP%\pypi_version_%RANDOM%.tmp"
powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $uri = 'https://pypi.org/pypi/%pkg%/json?ts=' + $ts; $attempt = 0; $version = $null; while ($attempt -lt 2 -and -not $version) { try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.info -and $result.info.version) { $version = $result.info.version } } catch { } if (-not $version -and $attempt -lt 1) { Start-Sleep -Seconds 1 } $attempt++ } if ($version) { Write-Output $version }" >"%tmpfile%" 2>nul
if exist "%tmpfile%" (
    for /f "usebackq delims=" %%v in ("%tmpfile%") do (
        if not "%%v"=="" set "%outvar%=%%v"
    )
    del "%tmpfile%" >nul 2>nul
)
exit /b 0

:get_latest_npm_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
set "tmpfile=%TEMP%\npm_version_%RANDOM%.tmp"
powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $uri = 'https://registry.npmjs.org/%pkg%/latest?ts=' + $ts; $attempt = 0; $version = $null; while ($attempt -lt 2 -and -not $version) { try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.version) { $version = $result.version } } catch { } if (-not $version -and $attempt -lt 1) { Start-Sleep -Seconds 1 } $attempt++ } if ($version) { Write-Output $version }" >"%tmpfile%" 2>nul
if exist "%tmpfile%" (
    for /f "usebackq delims=" %%v in ("%tmpfile%") do (
        if not "%%v"=="" set "%outvar%=%%v"
    )
    del "%tmpfile%" >nul 2>nul
)
exit /b 0

REM Get npm's own installed version
:get_installed_npm_self_version
set "outvar=%~1"
set "%outvar%="
call :resolve_npm_toolchain
if errorlevel 1 exit /b 0
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" --version" 2^>nul') do (
    if not "%%v"=="" set "%outvar%=%%v"
)
exit /b 0

REM Get npm own newest INSTALLABLE version.
REM
REM The dist-tag latest is not necessarily installable: npm 12 restricts
REM engines.node to the even-numbered LTS lines plus 26 and above, so it
REM excludes odd-numbered non-LTS lines such as node 25 and installing it
REM there aborts with EBADENGINE. Ask instead for the newest release the
REM resolved node.exe accepts.
:get_latest_npm_self_version
	set "outvar=%~1"
	set "%outvar%="
	where curl >nul 2>nul
	if errorlevel 1 exit /b 0
	if not defined NODE_BIN call :resolve_npm_toolchain
	set "NPMSELF_NODEVER="
	if defined NODE_BIN for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" --version" 2^>nul') do set "NPMSELF_NODEVER=%%v"
	call :get_npm_installable_version "!NPMSELF_NODEVER!" %outvar%
	exit /b 0

REM Shared engine-aware npm version picker.
REM   arg 1 = node version to test against, may be empty or vX.Y.Z
REM   arg 2 = name of the variable that receives the chosen npm version
REM
REM The decision runs in the resolved node.exe rather than in
REM PowerShell: Windows PowerShell 5.1 ConvertFrom-Json enforces a maxJsonLength
REM near 2 MB and the abbreviated packument is larger than that, so parsing it
REM in PowerShell would throw on exactly the machines this check exists for.
REM node is already a hard precondition of both call sites.
REM
REM NPMPICK_B64 below is the base64 of that script. install_coding_tools.sh
REM carries the readable twin: semver_comparator_satisfied, semver_range_satisfied
REM and npm_pick_installable_version. The two MUST stay in agreement.
REM
REM Fails OPEN everywhere: no node, no network, an unreadable document or
REM a range syntax the evaluator does not implement all fall through to
REM :npmpick_legacy, which is the pre-check behavior of asking the registry
REM for whatever it calls latest.
:get_npm_installable_version
set "npmpick_nodever=%~1"
set "npmpick_out=%~2"
set "%npmpick_out%="
if not defined NODE_BIN call :resolve_npm_toolchain
if not defined NODE_BIN goto npmpick_legacy

set "NPMPICK_B64=%TEMP%\npmpick-%RANDOM%%RANDOM%.b64"
set "NPMPICK_JS=%TEMP%\npmpick-%RANDOM%%RANDOM%.js"
> "%NPMPICK_B64%" echo dmFyIGh0dHBzID0gcmVxdWlyZSgiaHR0cHMiKTsKZnVuY3Rpb24gZmV0Y2hKc29uKHBhdGgsIGFjY2VwdCwgY2IpIHsKICB2YXIgaGRyID0geyAiY2FjaGUtY29udHJvbCI6ICJuby1jYWNoZSIgfTsKICBpZiAoYWNjZXB0KSB7IGhkci5hY2NlcHQgPSBhY2NlcHQ7IH0KICB2YXIgcmVxID0gaHR0cHMucmVxdWVzdCgKICAgIHsgaG9zdDogInJlZ2lzdHJ5Lm5wbWpzLm9yZyIsIHBhdGg6IHBhdGgsIG1ldGhvZDogIkdFVCIsIGhlYWRlcnM6IGhkciwgdGltZW91dDogMjUwMDAgfSwKICAgIGZ1bmN0aW9uIChyZXMpIHsKICAgICAgaWYgKHJlcy5zdGF0dXNDb2RlICE9PSAyMDApIHsgcmVzLnJlc3VtZSgpOyByZXR1cm4gY2IobnVsbCk7IH0KICAgICAgdmFyIGQgPSAiIjsKICAgICAgcmVzLnNldEVuY29kaW5nKCJ1dGY4Iik7CiAgICAgIHJlcy5vbigiZGF0YSIsIGZ1bmN0aW9uIChjKSB7IGQgKz0gYzsgfSk7CiAgICAgIHJlcy5vbigiZW5kIiwgZnVuY3Rpb24gKCkgeyB0cnkgeyBjYihKU09OLnBhcnNlKGQpKTsgfSBjYXRjaCAoZSkgeyBjYihudWxsKTsgfSB9KTsKICAgIH0KICApOwogIHJlcS5vbigiZXJyb3IiLCBmdW5jdGlvbiAoKSB7IGNiKG51bGwpOyB9KTsKICByZXEub24oInRpbWVvdXQiLCBmdW5jdGlvbiAoKSB7IHJlcS5kZXN0cm95KCk7IGNiKG51bGwpOyB9KTsKICByZXEuZW5kKCk7Cn0KZnVuY3Rpb24gdHJpcChzKSB7IHZhciBwID0gcy5zcGxpdCgiLiIpOyByZXR1cm4gWyArcFswXSwgK3BbMV0sICtwWzJdIF07IH0KZnVuY3Rpb24gY21wKGEsIGIpIHsgdmFyIHggPSB0cmlwKGEpLCB5ID0gdHJpcChiKTsgZm9yICh2YXIgaSA9IDA7IGkgPCAzOyBpKyspIHsgaWYgKHhbaV0gIT09IHlbaV0pIHsgcmV0dXJuIHhbaV0gLSB5W2ldOyB9IH0gcmV0dXJuIDA7IH0KLy8g
>>"%NPMPICK_B64%" echo MCA9IHNhdGlzZmllZCwgMSA9IG5vdCBzYXRpc2ZpZWQsIDIgPSB1bnN1cHBvcnRlZCBzeW50YXggKGNhbGxlciBmYWlscyBvcGVuKQpmdW5jdGlvbiBjb21wYXJhdG9yT2sodmVyLCBjb21wKSB7CiAgaWYgKGNvbXAgPT09ICIiIHx8IGNvbXAgPT09ICIqIiB8fCBjb21wID09PSAieCIgfHwgY29tcCA9PT0gIlgiKSB7IHJldHVybiAwOyB9CiAgdmFyIG9wID0gIj0iLCByZXN0ID0gY29tcDsKICB2YXIgdHdvID0gY29tcC5zdWJzdHJpbmcoMCwgMik7CiAgaWYgKHR3byA9PT0gIj49IiB8fCB0d28gPT09ICI8PSIpIHsgb3AgPSB0d287IHJlc3QgPSBjb21wLnN1YnN0cmluZygyKTsgfQogIGVsc2UgewogICAgdmFyIG9uZSA9IGNvbXAuY2hhckF0KDApOwogICAgaWYgKG9uZSA9PT0gIj4iIHx8IG9uZSA9PT0gIjwiIHx8IG9uZSA9PT0gIl4iIHx8IG9uZSA9PT0gIn4iIHx8IG9uZSA9PT0gIj0iKSB7IG9wID0gb25lOyByZXN0ID0gY29tcC5zdWJzdHJpbmcoMSk7IH0KICB9CiAgaWYgKHJlc3QuY2hhckF0KDApID09PSAidiIgfHwgcmVzdC5jaGFyQXQoMCkgPT09ICJWIikgeyByZXN0ID0gcmVzdC5zdWJzdHJpbmcoMSk7IH0KICBpZiAoIS9eWzAtOV0rKFwuWzAtOV0rKT8oXC5bMC05XSspPyQvLnRlc3QocmVzdCkpIHsgcmV0dXJuIDI7IH0KICB2YXIgcCA9IHJlc3Quc3BsaXQoIi4iKSwgcGFydHMgPSBwLmxlbmd0aDsKICB2YXIgbWFqID0gK3BbMF0sIG1pbiA9IHBhcnRzID4gMSA/ICtwWzFdIDogMCwgcGF0ID0gcGFydHMgPiAyID8gK3BbMl0gOiAwOwogIHZhciBsb3dlciA9IG1haiArICIuIiArIG1pbiArICIuIiArIHBhdCwgdXBwZXIgPSBudWxsLCBleGFjdCA9IGZhbHNlOwogIGlmIChvcCA9PT0gIl4iKSB7CiAgICBpZiAocGFydHMgPT09IDEgfHwgbWFqID4gMCkgeyB1cHBl
>>"%NPMPICK_B64%" echo ciA9IChtYWogKyAxKSArICIuMC4wIjsgfQogICAgZWxzZSBpZiAobWluID4gMCkgeyB1cHBlciA9ICIwLiIgKyAobWluICsgMSkgKyAiLjAiOyB9CiAgICBlbHNlIGlmIChwYXJ0cyA9PT0gMykgeyB1cHBlciA9ICIwLjAuIiArIChwYXQgKyAxKTsgfQogICAgZWxzZSB7IHVwcGVyID0gIjAuMS4wIjsgfQogIH0gZWxzZSBpZiAob3AgPT09ICJ+IikgewogICAgdXBwZXIgPSBwYXJ0cyA9PT0gMSA/IChtYWogKyAxKSArICIuMC4wIiA6IG1haiArICIuIiArIChtaW4gKyAxKSArICIuMCI7CiAgfSBlbHNlIGlmIChvcCA9PT0gIj0iKSB7CiAgICBpZiAocGFydHMgPT09IDEpIHsgdXBwZXIgPSAobWFqICsgMSkgKyAiLjAuMCI7IH0KICAgIGVsc2UgaWYgKHBhcnRzID09PSAyKSB7IHVwcGVyID0gbWFqICsgIi4iICsgKG1pbiArIDEpICsgIi4wIjsgfQogICAgZWxzZSB7IGV4YWN0ID0gdHJ1ZTsgfQogIH0KICB2YXIgYyA9IGNtcCh2ZXIsIGxvd2VyKTsKICBpZiAob3AgPT09ICI+PSIpIHsgcmV0dXJuIGMgPCAwID8gMSA6IDA7IH0KICBpZiAob3AgPT09ICI+IikgeyByZXR1cm4gYyA+IDAgPyAwIDogMTsgfQogIGlmIChvcCA9PT0gIjwiKSB7IHJldHVybiBjIDwgMCA/IDAgOiAxOyB9CiAgaWYgKG9wID09PSAiPD0iKSB7IHJldHVybiBjID4gMCA/IDEgOiAwOyB9CiAgaWYgKGMgPCAwKSB7IHJldHVybiAxOyB9CiAgaWYgKGV4YWN0KSB7IHJldHVybiBjID09PSAwID8gMCA6IDE7IH0KICByZXR1cm4gY21wKHZlciwgdXBwZXIpIDwgMCA/IDAgOiAxOwp9Ci8vIDAgPSBzYXRpc2ZpZWQsIDEgPSBub3Qgc2F0aXNmaWVkLCAyID0gdW5zdXBwb3J0ZWQgc3ludGF4CmZ1bmN0aW9uIHJhbmdlT2sodmVyLCByYW5nZSkgewogIGlmICh0eXBlb2YgcmFuZ2UgIT09ICJzdHJpbmciKSB7IHJldHVy
>>"%NPMPICK_B64%" echo biAwOyB9CiAgcmFuZ2UgPSByYW5nZS50cmltKCk7CiAgaWYgKHJhbmdlID09PSAiIiB8fCByYW5nZSA9PT0gIioiKSB7IHJldHVybiAwOyB9CiAgdmFyIHVuc3VwcG9ydGVkID0gMDsKICB2YXIgYWx0cyA9IHJhbmdlLnNwbGl0KCJ8fCIpOwogIGZvciAodmFyIGkgPSAwOyBpIDwgYWx0cy5sZW5ndGg7IGkrKykgewogICAgdmFyIGFsdCA9IGFsdHNbaV0udHJpbSgpOwogICAgaWYgKGFsdCA9PT0gIiIpIHsgdW5zdXBwb3J0ZWQgPSAxOyBjb250aW51ZTsgfQogICAgdmFyIGNvbXBzID0gYWx0LnNwbGl0KC9ccysvKSwgYWxsT2sgPSAxLCBhbHRVbnN1cHBvcnRlZCA9IDA7CiAgICAvLyBObyBzaG9ydC1jaXJjdWl0IG9uIGEgbWVyZWx5IHVuc2F0aXNmaWVkIGNvbXBhcmF0b3I6IHN0b3BwaW5nIGVhcmx5IHdvdWxkCiAgICAvLyBoaWRlIGFuIHVuc3VwcG9ydGVkIGNvbXBhcmF0b3IgbGF0ZXIgaW4gdGhlIHNhbWUgY29uanVuY3Rpb24gYW5kIHByb2R1Y2UKICAgIC8vIGEgY29uZmlkZW50ICJubyIgZm9yIGFuIGV4cHJlc3Npb24gdGhpcyBldmFsdWF0b3IgY2Fubm90IHJlYWQuCiAgICBmb3IgKHZhciBqID0gMDsgaiA8IGNvbXBzLmxlbmd0aDsgaisrKSB7CiAgICAgIHZhciByYyA9IGNvbXBhcmF0b3JPayh2ZXIsIGNvbXBzW2pdKTsKICAgICAgaWYgKHJjID09PSAyKSB7IGFsdFVuc3VwcG9ydGVkID0gMTsgfQogICAgICBlbHNlIGlmIChyYyAhPT0gMCkgeyBhbGxPayA9IDA7IH0KICAgIH0KICAgIGlmIChhbHRVbnN1cHBvcnRlZCkgeyB1bnN1cHBvcnRlZCA9IDE7IGNvbnRpbnVlOyB9CiAgICBpZiAoYWxsT2spIHsgcmV0dXJuIDA7IH0KICB9CiAgcmV0dXJuIHVuc3VwcG9ydGVkID8gMiA6IDE7Cn0KZnVuY3Rpb24gb3V0KHYpIHsgaWYgKHYpIHsgcHJvY2Vzcy5zdGRvdXQud3Jp
>>"%NPMPICK_B64%" echo dGUoU3RyaW5nKHYpKTsgfSB9Ci8vIExvY2F0ZSB0aGUgdmVyc2lvbiBhcmd1bWVudCB3aXRob3V0IGRlcGVuZGluZyBvbiBhcmd2IGxheW91dDogYXJndlsxXSBpcyB0aGUKLy8gZmlyc3QgYXJndW1lbnQgdW5kZXIgIm5vZGUgLWUiIGJ1dCB0aGUgc2NyaXB0IHBhdGggd2hlbiBydW4gYXMgYSBmaWxlLgp2YXIgbm9kZVZlciA9ICIiOwpmb3IgKHZhciBhaSA9IDE7IGFpIDwgcHJvY2Vzcy5hcmd2Lmxlbmd0aDsgYWkrKykgewogIHZhciBjYW5kID0gU3RyaW5nKHByb2Nlc3MuYXJndlthaV0pLnJlcGxhY2UoL152LywgIiIpLnRyaW0oKTsKICBpZiAoL15bMC05XStcLlswLTldK1wuWzAtOV0rLy50ZXN0KGNhbmQpKSB7IG5vZGVWZXIgPSBjYW5kOyBicmVhazsgfQp9CmZldGNoSnNvbigiL25wbS9sYXRlc3Q/dHM9IiArIERhdGUubm93KCksIG51bGwsIGZ1bmN0aW9uIChsYXRlc3REb2MpIHsKICBpZiAoIWxhdGVzdERvYyB8fCB0eXBlb2YgbGF0ZXN0RG9jLnZlcnNpb24gIT09ICJzdHJpbmciKSB7IHJldHVybiBvdXQoIiIpOyB9CiAgdmFyIGxhdGVzdFZlciA9IGxhdGVzdERvYy52ZXJzaW9uOwogIHZhciBsYXRlc3RSYW5nZSA9IGxhdGVzdERvYy5lbmdpbmVzICYmIHR5cGVvZiBsYXRlc3REb2MuZW5naW5lcy5ub2RlID09PSAic3RyaW5nIiA/IGxhdGVzdERvYy5lbmdpbmVzLm5vZGUgOiAiIjsKICBpZiAoIW5vZGVWZXIgfHwgIS9eWzAtOV0rXC5bMC05XStcLlswLTldKy8udGVzdChub2RlVmVyKSkgeyByZXR1cm4gb3V0KGxhdGVzdFZlcik7IH0KICB2YXIgcmMgPSByYW5nZU9rKG5vZGVWZXIsIGxhdGVzdFJhbmdlKTsKICBpZiAocmMgIT09IDEpIHsgcmV0dXJuIG91dChsYXRlc3RWZXIpOyB9CiAgZmV0Y2hKc29uKCIvbnBtIiwgImFwcGxpY2F0aW9uL3ZuZC5ucG0uaW5zdGFs
>>"%NPMPICK_B64%" echo bC12MStqc29uIiwgZnVuY3Rpb24gKGRvYykgewogICAgaWYgKCFkb2MgfHwgIWRvYy52ZXJzaW9ucyB8fCAhZG9jWyJkaXN0LXRhZ3MiXSB8fCAhZG9jWyJkaXN0LXRhZ3MiXS5sYXRlc3QpIHsgcmV0dXJuIG91dChsYXRlc3RWZXIpOyB9CiAgICB2YXIgY2FwID0gZG9jWyJkaXN0LXRhZ3MiXS5sYXRlc3Q7CiAgICB2YXIgcm93cyA9IE9iamVjdC5rZXlzKGRvYy52ZXJzaW9ucykKICAgICAgLmZpbHRlcihmdW5jdGlvbiAodikgeyByZXR1cm4gL15bMC05XStcLlswLTldK1wuWzAtOV0rJC8udGVzdCh2KTsgfSkKICAgICAgLmZpbHRlcihmdW5jdGlvbiAodikgeyByZXR1cm4gY21wKHYsIGNhcCkgPD0gMDsgfSkKICAgICAgLnNvcnQoZnVuY3Rpb24gKGEsIGIpIHsgcmV0dXJuIGNtcChiLCBhKTsgfSk7CiAgICBmb3IgKHZhciBpID0gMDsgaSA8IHJvd3MubGVuZ3RoOyBpKyspIHsKICAgICAgdmFyIGUgPSBkb2MudmVyc2lvbnNbcm93c1tpXV0uZW5naW5lczsKICAgICAgdmFyIHIgPSBlICYmIHR5cGVvZiBlLm5vZGUgPT09ICJzdHJpbmciID8gZS5ub2RlIDogIiI7CiAgICAgIHZhciBrID0gcmFuZ2VPayhub2RlVmVyLCByKTsKICAgICAgaWYgKGsgPT09IDApIHsgcmV0dXJuIG91dChyb3dzW2ldKTsgfQogICAgICBpZiAoayA9PT0gMikgeyByZXR1cm4gb3V0KGxhdGVzdFZlcik7IH0KICAgIH0KICAgIHJldHVybiBvdXQobGF0ZXN0VmVyKTsKICB9KTsKfSk7Cg==
powershell -NoProfile -ExecutionPolicy Bypass -Command "[IO.File]::WriteAllBytes($env:NPMPICK_JS,[Convert]::FromBase64String(((Get-Content -Raw $env:NPMPICK_B64) -replace '\s','')))" >nul 2>nul
del "%NPMPICK_B64%" >nul 2>nul
if not exist "%NPMPICK_JS%" goto npmpick_legacy
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" "%NPMPICK_JS%" %npmpick_nodever%" 2^>nul') do set "%npmpick_out%=%%v"
del "%NPMPICK_JS%" >nul 2>nul
set "NPMPICK_B64="
set "NPMPICK_JS="
if defined %npmpick_out% exit /b 0

:npmpick_legacy
set "npmpick_tmp=%TEMP%\npm_self_version_%RANDOM%.tmp"
	powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $uri = 'https://registry.npmjs.org/npm/latest?ts=' + $ts; $attempt = 0; $version = $null; while ($attempt -lt 2 -and -not $version) { try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.version) { $version = $result.version } } catch { } if (-not $version -and $attempt -lt 1) { Start-Sleep -Seconds 1 } $attempt++ } if ($version) { Write-Output $version }" >"%npmpick_tmp%" 2>nul
	if exist "%npmpick_tmp%" (
	    for /f "usebackq delims=" %%v in ("%npmpick_tmp%") do (
	        if not "%%v"=="" set "%npmpick_out%=%%v"
	    )
	    del "%npmpick_tmp%" >nul 2>nul
	)
	exit /b 0


REM Resolve which npm the installer should actually install, as an explicit
REM version rather than the latest tag.
REM   arg 1 = a version already resolved elsewhere, may be empty or Unknown
REM   arg 2 = name of the variable that receives the result
REM
REM Installing the latest tag is what produced the reported EBADENGINE: the
REM menu can correctly offer 11.18.0 while the tag resolves to 12.0.1, so the
REM promise and the action disagree. Prefers the already-resolved figure, then
REM asks :get_npm_installable_version, and finally yields the literal latest
REM tag so a lookup failure can never block an upgrade that used to be offered.
:npm_install_target
set "npmtgt_pref=%~1"
set "npmtgt_out=%~2"
set "npmtgt_val="
echo %npmtgt_pref%| findstr /R /C:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>nul
if not errorlevel 1 set "npmtgt_val=%npmtgt_pref%"
if defined npmtgt_val goto npm_install_target_done
set "npmtgt_nodever="
if not defined NODE_BIN call :resolve_npm_toolchain
if defined NODE_BIN for /f "delims=" %%v in ('%ComSpec% /d /c ""!NODE_BIN!" --version" 2^>nul') do set "npmtgt_nodever=%%v"
call :get_npm_installable_version "!npmtgt_nodever!" npmtgt_val
echo !npmtgt_val!| findstr /R /C:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>nul
if errorlevel 1 set "npmtgt_val="
:npm_install_target_done
if not defined npmtgt_val set "npmtgt_val=latest"
set "%npmtgt_out%=%npmtgt_val%"
exit /b 0

REM ###############################################
REM npm install -g flag helper
REM ###############################################
REM npm 11.17 and newer do not run a package's own install/postinstall script
REM during a global npm install unless the package is allow-listed, and the
REM install still exits 0 -- so the installer printed SUCCESS on a broken tool:
REM opencode-ai kept a placeholder opencode binary. --allow-scripts=<name>
REM restores the script. npm older than 11.17 does not know the flag, so it is
REM passed only when the npm in use is 11.17 or newer; an unknown or
REM unparseable npm version passes no flag.
REM   arg 1 = package spec, e.g. opencode-ai, opencode-ai@latest, @ast-grep/cli
REM   arg 2 = name of the variable that receives "--allow-scripts=<name>", or empty
REM The flag takes the bare package NAME: a trailing "@<tag>" is stripped and a
REM leading scope such as "@scope/pkg" is kept. The npm version is read once
REM per run and cached in NPM_ALLOW_SCRIPTS.
:npm_allow_scripts_flag
set "npmas_spec=%~1"
set "npmas_out=%~2"
set "%npmas_out%="
if not defined npmas_spec exit /b 0
if "!NPM_ALLOW_SCRIPTS_READY!"=="1" goto npm_allow_scripts_name
set "NPM_ALLOW_SCRIPTS_READY=1"
set "NPM_ALLOW_SCRIPTS=0"
call :resolve_npm_toolchain
if errorlevel 1 goto npm_allow_scripts_name
set "npmas_ver="
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" --version" 2^>nul') do if not "%%v"=="" set "npmas_ver=%%v"
if not defined npmas_ver goto npm_allow_scripts_name
REM Same [version] comparison the MIN_NPM_VERSION checks use: -ge lets exactly
REM 11.17.0 through, and the catch branch turns an unparsable version into no flag.
set "AGENTIC_NPMAS_VER=!npmas_ver!"
powershell -NoProfile -Command "try { if ([version]$env:AGENTIC_NPMAS_VER -ge [version]'11.17.0') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>nul
set "npmas_ge=%errorlevel%"
set "AGENTIC_NPMAS_VER="
if not "%npmas_ge%"=="0" goto npm_allow_scripts_name
set "NPM_ALLOW_SCRIPTS=1"
:npm_allow_scripts_name
if not "!NPM_ALLOW_SCRIPTS!"=="1" exit /b 0
set "npmas_scoped=0"
if "!npmas_spec:~0,1!"=="@" set "npmas_scoped=1"
set "npmas_name="
for /f "tokens=1 delims=@" %%a in ("!npmas_spec!") do set "npmas_name=%%a"
if not defined npmas_name exit /b 0
if "!npmas_scoped!"=="1" set "npmas_name=@!npmas_name!"
set "%npmas_out%=--allow-scripts=!npmas_name!"
exit /b 0

REM Get latest version for native tools (e.g., Claude Code, MoAI-ADK)
:get_latest_native_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
if /I "%pkg%"=="claude-code" goto get_latest_native_claude
if /I "%pkg%"=="moai-adk" goto get_latest_native_moai
if /I "%pkg%"=="antigravity" goto get_latest_native_antigravity
exit /b 0

:get_latest_native_claude
set "tmpfile=%TEMP%\claude_code_version_%RANDOM%.tmp"
powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $uri = 'https://api.github.com/repos/anthropics/claude-code/releases/latest?ts=' + $ts; $headers = @{ 'User-Agent'='agentic-cli-installer'; 'Accept'='application/vnd.github+json' }; try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -Headers $headers -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.tag_name) { Write-Output ($result.tag_name -replace '^v','') } } catch { }" >"%tmpfile%" 2>nul
if exist "%tmpfile%" (
    for /f "usebackq delims=" %%v in ("%tmpfile%") do (
        if not "%%v"=="" set "%outvar%=%%v"
    )
    del "%tmpfile%" >nul 2>nul
)
exit /b 0

:get_latest_native_moai
set "tmpfile=%TEMP%\moai_adk_version_%RANDOM%.tmp"
powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $uri = 'https://api.github.com/repos/modu-ai/moai-adk/releases/latest?ts=' + $ts; $headers = @{ 'User-Agent'='agentic-cli-installer'; 'Accept'='application/vnd.github+json' }; try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -Headers $headers -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.tag_name) { $tag = $result.tag_name; $tag = $tag -replace '^go-',''; $tag = $tag -replace '^moai-adk-v',''; $tag = $tag -replace '^v',''; Write-Output $tag } } catch { }" >"%tmpfile%" 2>nul
if exist "%tmpfile%" (
    for /f "usebackq delims=" %%v in ("%tmpfile%") do (
        if not "%%v"=="" set "%outvar%=%%v"
    )
    del "%tmpfile%" >nul 2>nul
)
exit /b 0

:get_latest_native_antigravity
set "tmpfile=%TEMP%\antigravity_version_%RANDOM%.tmp"
REM Query Antigravity's official release manifest - the same Cloud Run auto-updater endpoint its installer uses.
powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; $arch = $env:PROCESSOR_ARCHITECTURE; if ($arch -eq 'ARM64') { $plat = 'windows_arm64' } else { $plat = 'windows_amd64' }; $uri = 'https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/' + $plat + '.json'; try { $result = Invoke-RestMethod -UseBasicParsing -Uri $uri -TimeoutSec 10 -ErrorAction Stop; if ($result -and $result.version) { Write-Output ($result.version -replace '^v','') } } catch { }" >"%tmpfile%" 2>nul
if exist "%tmpfile%" (
    for /f "usebackq delims=" %%v in ("%tmpfile%") do (
        if not "%%v"=="" set "%outvar%=%%v"
    )
    del "%tmpfile%" >nul 2>nul
)
exit /b 0

REM Get installed version for native tools (e.g., Claude Code, MoAI-ADK)
:get_installed_native_version
set "pkg=%~1"
set "outvar=%~2"
set "%outvar%="
if /I "%pkg%"=="claude-code" (
    where claude >nul 2>nul
    if not errorlevel 1 (
        call :get_semver_from_command "claude" "--version" "%outvar%"
    )
)
if /I "%pkg%"=="moai-adk" (
    call :find_moai_binary MOAI_BIN
    if defined MOAI_BIN (
        call :get_semver_from_command "!MOAI_BIN!" "--version" "%outvar%"
        if not defined %outvar% call :get_semver_from_command "!MOAI_BIN!" "version" "%outvar%"
    )
)
if /I "%pkg%"=="antigravity" (
    where agy >nul 2>nul
    if not errorlevel 1 (
        call :get_semver_from_command "agy" "--version" "%outvar%"
    ) else if exist "%LOCALAPPDATA%\agy\bin\agy.exe" (
        REM Windows installs agy to %LOCALAPPDATA%\agy\bin; detect there before a terminal restart adds it to PATH.
        call :get_semver_from_command "%LOCALAPPDATA%\agy\bin\agy.exe" "--version" "%outvar%"
    )
)
exit /b 0

REM Check for npm-installed Claude Code (for migration)
:check_npm_claude_code
set "outvar=%~1"
set "%outvar%=0"
call :resolve_npm_toolchain 2>nul
if errorlevel 1 exit /b 0
REM Check if @anthropic-ai/claude-code is in npm list
set "NPM_CLAUDE_CHECK="
for /f "delims=" %%v in ('%ComSpec% /d /c ""!NPM_BIN!" list -g @anthropic-ai/claude-code" 2^>nul ^| findstr /C:@anthropic-ai/claude-code') do (
    set "NPM_CLAUDE_CHECK=%%v"
)
if defined NPM_CLAUDE_CHECK (
    set "%outvar%=1"
)
exit /b 0

REM Helper function for semantic version comparison
REM Implements SemVer 2.0.0 section 11 precedence, including pre-release
REM ordering: 3.0.0-rc12 ranks BELOW 3.0.0, and rc2 below rc10.
REM
REM The previous implementation cast both sides with [version], which throws
REM on any pre-release string, so every pre-release comparison landed in the
REM catch branch and returned "update" unconditionally. That was right for an
REM outdated pre-release, but it also returned "update" when the INSTALLED
REM side was the NEWER pre-release, e.g. 3.1.0-rc1 against latest 3.0.0,
REM which would push a downgrade.
REM
REM Windows PowerShell 5.1 has no [SemanticVersion] type - that type is PS 6
REM and later - so the comparison is written in plain PowerShell that runs on
REM 5.1, passed as an encoded command to avoid cmd quoting issues.
REM
REM VC_SEMVER_B64 decodes to a script that:
REM   1. reads installed and latest from the AGENTIC_VC_ environment vars
REM   2. parses each into major, minor, optional patch, optional pre-release
REM   3. compares major, then minor, then patch numerically
REM   4. on an equal core, a version with NO pre-release outranks one with a
REM      pre-release, per SemVer 11.3
REM   5. when both have a pre-release, compares dot-separated identifiers
REM      left to right per SemVer 11.4: numeric identifiers numerically,
REM      numeric ranking below alphanumeric, alphanumeric by ordinal, and a
REM      longer identifier list outranking a shorter equal prefix
REM   6. prints update when installed is lower, otherwise current
REM
REM semver_compare_core in install_coding_tools.sh is the readable line-by-
REM line twin of this script; the two MUST stay in agreement. To audit the
REM blob: decode VC_SEMVER_B64 as base64 to UTF-16LE text.
:version_compare_semver
set "vc_installed=%~1"
set "vc_latest=%~2"
set "vc_outvar=%~3"
set "vc_result="

REM Guard vocabulary matches the bash version_compare: missing / unknown.
REM Each guard is a standalone if with no chaining operator, so the
REM fall-through path to the PowerShell comparison is unambiguous.
if "%vc_installed%"=="Not Installed" set "vc_result=missing"
if "%vc_installed%"=="" set "vc_result=unknown"
if "%vc_installed%"=="Unknown" set "vc_result=unknown"
if "%vc_latest%"=="" set "vc_result=unknown"
if "%vc_latest%"=="Unknown" set "vc_result=unknown"
if defined vc_result goto vc_semver_return

set "VC_SEMVER_B64=JABpACAAPQAgACQAZQBuAHYAOgBBAEcARQBOAFQASQBDAF8AVgBDAF8ASQBOAFMAVABBAEwATABFAEQACgAkAGwAIAA9ACAAJABlAG4AdgA6AEEARwBFAE4AVABJAEMAXwBWAEMAXwBMAEEAVABFAFMAVAAKACQAcgBlACAAPQAgACcAKABcAGQAKwApAFwALgAoAFwAZAArACkAKAA/ADoAXAAuACgAXABkACsAKQApAD8AKAA/ADoALQAoAFsAMAAtADkAQQAtAFoAYQAtAHoAXAAuAC0AXQArACkAKQA/ACcACgBmAHUAbgBjAHQAaQBvAG4AIABHAGUAdAAtAFYAUABhAHIAdABzACgAJABzACkAIAB7AAoAIAAgAGkAZgAgACgALQBuAG8AdAAgACQAcwApACAAewAgAHIAZQB0AHUAcgBuACAAJABuAHUAbABsACAAfQAKACAAIAAkAG0AIAA9ACAAWwByAGUAZwBlAHgAXQA6ADoATQBhAHQAYwBoACgAKAAkAHMAIAAtAHIAZQBwAGwAYQBjAGUAIAAnAF4AWwB2AFYAXQAnACwAIAAnACcAKQAsACAAJAByAGUAKQAKACAAIABpAGYAIAAoAC0AbgBvAHQAIAAkAG0ALgBTAHUAYwBjAGUAcwBzACkAIAB7ACAAcgBlAHQAdQByAG4AIAAkAG4AdQBsAGwAIAB9AAoAIAAgACQAcAAgAD0AIAAwAAoAIAAgAGkAZgAgACgAJABtAC4ARwByAG8AdQBwAHMAWwAzAF0ALgBTAHUAYwBjAGUAcwBzACkAIAB7ACAAJABwACAAPQAgAFsAaQBuAHQAXQAkAG0ALgBHAHIAbwB1AHAAcwBbADMAXQAuAFYAYQBsAHUAZQAgAH0ACgAgACAAJABwAHIAZQAgAD0AIAAnACcACgAgACAAaQBmACAAKAAkAG0ALgBHAHIAbwB1AHAAcwBbADQAXQAuAFMAdQBjAGMAZQBzAHMAKQAgAHsAIAAkAHAAcgBlACAAPQAgACQAbQAuAEcAcgBvAHUAcABzAFsANABdAC4AVgBhAGwAdQBlACAAfQAKACAAIAByAGUAdAB1AHIAbgAgAEAAewAgAE4AIAA9ACAAQAAoAFsAaQBuAHQAXQAkAG0ALgBHAHIAbwB1AHAAcwBbADEAXQAuAFYAYQBsAHUAZQAsACAAWwBpAG4AdABdACQAbQAuAEcAcgBvAHUAcABzAFsAMgBdAC4AVgBhAGwAdQBlACwAIAAkAHAAKQA7ACAAUAAgAD0AIAAkAHAAcgBlACAAfQAKAH0ACgBmAHUAbgBjAHQAaQBvAG4AIABDAG8AbQBwAGEAcgBlAC0AVgBJAGQAKAAkAGEALAAgACQAYgApACAAewAKACAAIAAkAGEAbgAgAD0AIAAkAGEAIAAtAG0AYQB0AGMAaAAgACcAXgBcAGQAKwAkACcACgAgACAAJABiAG4AIAA9ACAAJABiACAALQBtAGEAdABjAGgAIAAnAF4AXABkACsAJAAnAAoAIAAgAGkAZgAgACgAJABhAG4AIAAtAGEAbgBkACAAJABiAG4AKQAgAHsAIAByAGUAdAB1AHIAbgAgAFsAbABvAG4AZwBdACQAYQAgAC0AIABbAGwAbwBuAGcAXQAkAGIAIAB9AAoAIAAgAGkAZgAgACgAJABhAG4AKQAgAHsAIAByAGUAdAB1AHIAbgAgAC0AMQAgAH0ACgAgACAAaQBmACAAKAAkAGIAbgApACAAewAgAHIAZQB0AHUAcgBuACAAMQAgAH0ACgAgACAAJABzAHAAIAA9ACAAJwBeACgALgAqAFsAXgAwAC0AOQBdACkAKABbADAALQA5AF0AKwApACQAJwAKACAAIAAkAHgAIAA9ACAAWwByAGUAZwBlAHgAXQA6ADoATQBhAHQAYwBoACgAJABhACwAIAAkAHMAcAApAAoAIAAgACQAeQAgAD0AIABbAHIAZQBnAGUAeABdADoAOgBNAGEAdABjAGgAKAAkAGIALAAgACQAcwBwACkACgAgACAAaQBmACAAKAAkAHgALgBTAHUAYwBjAGUAcwBzACAALQBhAG4AZAAgACQAeQAuAFMAdQBjAGMAZQBzAHMAIAAtAGEAbgBkACAAKAAkAHgALgBHAHIAbwB1AHAAcwBbADEAXQAuAFYAYQBsAHUAZQAgAC0AYwBlAHEAIAAkAHkALgBHAHIAbwB1AHAAcwBbADEAXQAuAFYAYQBsAHUAZQApACkAIAB7AAoAIAAgACAAIAByAGUAdAB1AHIAbgAgAFsAbABvAG4AZwBdACQAeAAuAEcAcgBvAHUAcABzAFsAMgBdAC4AVgBhAGwAdQBlACAALQAgAFsAbABvAG4AZwBdACQAeQAuAEcAcgBvAHUAcABzAFsAMgBdAC4AVgBhAGwAdQBlAAoAIAAgAH0ACgAgACAAcgBlAHQAdQByAG4AIABbAHMAdAByAGkAbgBnAF0AOgA6AEMAbwBtAHAAYQByAGUATwByAGQAaQBuAGEAbAAoACQAYQAsACAAJABiACkACgB9AAoAJAB2AGkAIAA9ACAARwBlAHQALQBWAFAAYQByAHQAcwAgACQAaQAKACQAdgBsACAAPQAgAEcAZQB0AC0AVgBQAGEAcgB0AHMAIAAkAGwACgBpAGYAIAAoACgAJABuAHUAbABsACAALQBlAHEAIAAkAHYAaQApACAALQBvAHIAIAAoACQAbgB1AGwAbAAgAC0AZQBxACAAJAB2AGwAKQApACAAewAgAFcAcgBpAHQAZQAtAE8AdQB0AHAAdQB0ACAAJwB1AG4AawBuAG8AdwBuACcAOwAgAGUAeABpAHQAIAB9AAoAJABjACAAPQAgADAACgBmAG8AcgAgACgAJABrACAAPQAgADAAOwAgACQAawAgAC0AbAB0ACAAMwA7ACAAJABrACsAKwApACAAewAgAGkAZgAgACgAJAB2AGkALgBOAFsAJABrAF0AIAAtAG4AZQAgACQAdgBsAC4ATgBbACQAawBdACkAIAB7ACAAJABjACAAPQAgACQAdgBpAC4ATgBbACQAawBdACAALQAgACQAdgBsAC4ATgBbACQAawBdADsAIABiAHIAZQBhAGsAIAB9ACAAfQAKAGkAZgAgACgAJABjACAALQBlAHEAIAAwACkAIAB7AAoAIAAgAGkAZgAgACgAKAAkAHYAaQAuAFAAIAAtAGUAcQAgACcAJwApACAALQBhAG4AZAAgACgAJAB2AGwALgBQACAALQBuAGUAIAAnACcAKQApACAAewAgACQAYwAgAD0AIAAxACAAfQAKACAAIABlAGwAcwBlAGkAZgAgACgAKAAkAHYAaQAuAFAAIAAtAG4AZQAgACcAJwApACAALQBhAG4AZAAgACgAJAB2AGwALgBQACAALQBlAHEAIAAnACcAKQApACAAewAgACQAYwAgAD0AIAAtADEAIAB9AAoAIAAgAGUAbABzAGUAaQBmACAAKAAkAHYAaQAuAFAAIAAtAG4AZQAgACcAJwApACAAewAKACAAIAAgACAAJABhACAAPQAgACQAdgBpAC4AUAAuAFMAcABsAGkAdAAoACcALgAnACkACgAgACAAIAAgACQAYgAgAD0AIAAkAHYAbAAuAFAALgBTAHAAbABpAHQAKAAnAC4AJwApAAoAIAAgACAAIAAkAG4AIAA9ACAAWwBNAGEAdABoAF0AOgA6AE0AYQB4ACgAJABhAC4ATABlAG4AZwB0AGgALAAgACQAYgAuAEwAZQBuAGcAdABoACkACgAgACAAIAAgAGYAbwByACAAKAAkAGsAIAA9ACAAMAA7ACAAJABrACAALQBsAHQAIAAkAG4AOwAgACQAawArACsAKQAgAHsACgAgACAAIAAgACAAIABpAGYAIAAoACQAawAgAC0AZwBlACAAJABhAC4ATABlAG4AZwB0AGgAKQAgAHsAIAAkAGMAIAA9ACAALQAxADsAIABiAHIAZQBhAGsAIAB9AAoAIAAgACAAIAAgACAAaQBmACAAKAAkAGsAIAAtAGcAZQAgACQAYgAuAEwAZQBuAGcAdABoACkAIAB7ACAAJABjACAAPQAgADEAOwAgAGIAcgBlAGEAawAgAH0ACgAgACAAIAAgACAAIAAkAGQAIAA9ACAAQwBvAG0AcABhAHIAZQAtAFYASQBkACAAJABhAFsAJABrAF0AIAAkAGIAWwAkAGsAXQAKACAAIAAgACAAIAAgAGkAZgAgACgAJABkACAALQBuAGUAIAAwACkAIAB7ACAAJABjACAAPQAgACQAZAA7ACAAYgByAGUAYQBrACAAfQAKACAAIAAgACAAfQAKACAAIAB9AAoAfQAKAGkAZgAgACgAJABjACAALQBsAHQAIAAwACkAIAB7ACAAVwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAnAHUAcABkAGEAdABlACcAIAB9ACAAZQBsAHMAZQAgAHsAIABXAHIAaQB0AGUALQBPAHUAdABwAHUAdAAgACcAYwB1AHIAcgBlAG4AdAAnACAAfQAKAA=="
set "AGENTIC_VC_INSTALLED=%vc_installed%"
set "AGENTIC_VC_LATEST=%vc_latest%"
for /f "delims=" %%r in ('powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand "%VC_SEMVER_B64%" 2^>nul') do set "vc_result=%%r"
set "AGENTIC_VC_INSTALLED="
set "AGENTIC_VC_LATEST="
set "VC_SEMVER_B64="
if not defined vc_result set "vc_result=unknown"

:vc_semver_return
set "%vc_outvar%=%vc_result%"
exit /b 0

REM ###############################################
REM INITIALIZATION
REM ###############################################

:initialize_tools
REM Always add npm as update-only tool #1
REM Shift all existing tools up by 1
REM Loop based on current TOOLS_COUNT to avoid hardcoded index drift
for /L %%i in (%TOOLS_COUNT%,-1,1) do (
    set /a "new_idx=%%i+1"
    call set "NAME_!new_idx!=%%NAME_%%i%%"
    call set "MGR_!new_idx!=%%MGR_%%i%%"
    call set "PKG_!new_idx!=%%PKG_%%i%%"
    call set "DESC_!new_idx!=%%DESC_%%i%%"
    call set "BIN_!new_idx!=%%BIN_%%i%%"
    call set "VERARG_!new_idx!=%%VERARG_%%i%%"
)
REM Now increment TOOLS_COUNT after shifting
set /a TOOLS_COUNT+=1
REM Add npm as tool 1
REM Avoid parentheses in tool names; they can break parsing inside parenthesized blocks.
set "NAME_1=npm - Node Package Manager"
set "MGR_1=npm-self"
set "PKG_1=npm"
set "DESC_1=npm - Node Package Manager"
set "BIN_1=npm"
set "VERARG_1=--version"
set "UPDATE_ONLY_1=1"

call :dbg %BLUE%[STEP]%NC% prefetch_latest_versions
if "%NO_PREFETCH%"=="1" (
    call :dbg %YELLOW%[INFO]%NC% Skipping latest-version prefetch; --no-prefetch is set.
    goto skip_prefetch
)

REM Try to create temp directory - try multiple locations
set "LATEST_CACHE_DIR="
if defined TEMP (
    set "LATEST_CACHE_DIR=%TEMP%\agentic_%RANDOM%"
    md "!LATEST_CACHE_DIR!" >nul 2>nul
)
if not exist "!LATEST_CACHE_DIR!" if defined TMP (
    set "LATEST_CACHE_DIR=%TMP%\agentic_%RANDOM%"
    md "!LATEST_CACHE_DIR!" >nul 2>nul
)
if not exist "!LATEST_CACHE_DIR!" (
    REM Fallback to current directory
    set "LATEST_CACHE_DIR=%CD%\agentic_cache_%RANDOM%"
    md "!LATEST_CACHE_DIR!" >nul 2>nul
)
if not exist "!LATEST_CACHE_DIR!" (
    call :dbg %YELLOW%[WARNING]%NC% Failed to create temp directory; skipping prefetch.
    goto skip_prefetch
)

set "LATEST_LIST_FILE=!LATEST_CACHE_DIR!\tools.txt"
> "!LATEST_LIST_FILE!" (
    for /L %%i in (1,1,%TOOLS_COUNT%) do (
        set "idx=%%i"
        call set "mgr=%%MGR_%%i%%"
        call set "mgr=%%mgr%%"
        call set "pkg=%%PKG_%%i%%"
        call set "pkg=%%pkg%%"
        echo !idx!^|!mgr!^|!pkg!
    )
)

REM Prefetch with individual timeout for each tool
echo Prefetching latest versions...
for /L %%i in (1,1,%TOOLS_COUNT%) do call :prefetch_one_tool_by_index %%i
if exist "!LATEST_LIST_FILE!" del "!LATEST_LIST_FILE!" >nul 2>nul

:skip_prefetch
for /L %%i in (1,1,%TOOLS_COUNT%) do call :init_tool %%i
if defined LATEST_CACHE_DIR (
    rd /s /q "%LATEST_CACHE_DIR%" >nul 2>nul
)
REM Clear the progress line
echo.
exit /b 0

:prefetch_one_tool_by_index
set "idx=%~1"
call set "mgr=%%MGR_%idx%%%"
call set "mgr=%%mgr%%"
call set "pkg=%%PKG_%idx%%%"
call set "pkg=%%pkg%%"
call :prefetch_one_tool "%idx%" "!mgr!" "!pkg!"
exit /b 0

:prefetch_one_tool
	set "p_idx=%~1"
	set "p_mgr=%~2"
	set "p_pkg=%~3"
	set "VERSION="

	REM NOTE: Avoid `for /f ('powershell ...')` here. Parentheses in the PowerShell
	REM snippets can break cmd.exe parsing inside blocks, causing ". was unexpected at this time."
	if /I "!p_mgr!"=="uv" (
	    call :get_latest_pypi_version "!p_pkg!" VERSION
	) else if /I "!p_mgr!"=="npm-self" (
	    call :get_latest_npm_self_version VERSION
	) else if /I "!p_mgr!"=="npm" (
	    call :get_latest_npm_version "!p_pkg!" VERSION
	) else if /I "!p_mgr!"=="addon" (
	    call :get_latest_npm_version "!p_pkg!" VERSION
	) else if /I "!p_mgr!"=="native" (
	    call :get_latest_native_version "!p_pkg!" VERSION
	)
	if defined VERSION if defined LATEST_CACHE_DIR (
	    echo !VERSION!>"!LATEST_CACHE_DIR!\latest_!p_idx!.txt"
	)
	exit /b 0

:init_tool
set "idx=%~1"
call set "mgr=%%MGR_%idx%%%"
call set "mgr=%%mgr%%"
call set "pkg=%%PKG_%idx%%%"
call set "pkg=%%pkg%%"
call set "desc=%%DESC_%idx%%%"
call set "desc=%%desc%%"
call set "bin=%%BIN_%idx%%%"
call set "bin=%%bin%%"
call set "verarg=%%VERARG_%idx%%%"
call set "verarg=%%verarg%%"

REM Show progress
if "%DEBUG%"=="1" (
    echo %BLUE%[INFO]%NC% Checking: %CYAN%!desc!%NC%
) else if "%NO_COLOR%"=="1" (
    echo [INFO] Checking: !desc!
) else (
    echo %BLUE%[INFO]%NC% Checking: %CYAN%!desc!%NC%
)

	    set "ONPATH=0"
	    set "BINPATH="
	    if defined bin (
	        REM Prefer an executable the shell can actually run (where can return extensionless stubs first).
	        set "BEST_SCORE=99"
	        set "IS_NPM_MGR=0"
	        if /I "!mgr!"=="npm" set "IS_NPM_MGR=1"
	        if /I "!mgr!"=="npm-self" set "IS_NPM_MGR=1"
	        for /f "delims=" %%p in ('where !bin! 2^>nul') do (
	            set "SKIP_CAND=0"
	            if "!IS_NPM_MGR!"=="1" (
	                call :is_conda_path "%%p"
	                if not errorlevel 1 set "SKIP_CAND=1"
	            )
	            if "!SKIP_CAND!"=="0" (
	                set "cand=%%p"
	                set "ext=%%~xp"
	                set "score=90"
	                if /I "%%~xp"==".exe" set "score=10"
	                if /I "%%~xp"==".cmd" set "score=20"
	                if /I "%%~xp"==".bat" set "score=30"
	                if /I "%%~xp"==".com" set "score=40"
	                if /I "%%~xp"==".ps1" set "score=50"
	                if "%%~xp"=="" set "score=80"
	                if !score! LSS !BEST_SCORE! (
	                    set "BEST_SCORE=!score!"
	                    set "BINPATH=%%p"
	                )
	            )
	        )
	        if defined BINPATH set "ONPATH=1"
    )
    call :dbg %BLUE%[DEBUG]%NC% tool !idx! bin=!bin! binpath=!BINPATH! onpath=!ONPATH!

    set "INST="
    REM Prefer manager-specific detection; avoids invoking broken shims and finds off-PATH installs
    if /I "!mgr!"=="npm-self" (
        call :get_installed_npm_self_version INST
    ) else if /I "!mgr!"=="npm" (
        call :get_installed_npm_version "!pkg!" INST
    ) else if /I "!mgr!"=="uv" (
        call :get_installed_uv_version "!pkg!" INST
    ) else if /I "!mgr!"=="addon" (
        call :get_installed_addon_version "!pkg!" INST
    ) else if /I "!mgr!"=="native" (
        call :get_installed_native_version "!pkg!" INST
    )

    REM Fall back to the CLI only when manager lookup failed and the tool is on PATH (skip uv/npm shims)
    if not defined INST (
        if /I not "!mgr!"=="uv" if /I not "!mgr!"=="npm" if /I not "!mgr!"=="npm-self" if "!ONPATH!"=="1" (
            if defined BINPATH (
                call :get_semver_from_command "!BINPATH!" "!verarg!" INST
            ) else (
                call :get_semver_from_command "!bin!" "!verarg!" INST
            )
        )
    )

set "LATEST="
if defined LATEST_CACHE_DIR (
    set "latest_file=!LATEST_CACHE_DIR!\latest_!idx!.txt"
    if exist "!latest_file!" (
        for /f "usebackq delims=" %%v in ("!latest_file!") do (
            if not "%%v"=="" set "LATEST=%%v"
        )
    )
)

    if not defined INST set "INST=Not Installed"
    if not defined LATEST set "LATEST=Unknown"

	set "INST_%idx%=%INST%"
	set "LAT_%idx%=%LATEST%"
	set "ONPATH_%idx%=%ONPATH%"

REM Set default action based on status
REM Only auto-select tools that need updates, not new installations
if "!INST!"=="Not Installed" (
    set "ACT_%idx%=0"
    set "SEL_%idx%=0"
) else if "!LATEST!"=="Unknown" (
    set "ACT_%idx%=0"
    set "SEL_%idx%=0"
) else (
    REM Use semantic version comparison
    call :version_compare_semver "!INST!" "!LATEST!" VERSION_STATUS
    if "!VERSION_STATUS!"=="update" (
        set "ACT_%idx%=3"
        set "SEL_%idx%=1"
    ) else (
        set "ACT_%idx%=0"
        set "SEL_%idx%=0"
    )
)
exit /b 0

REM ###############################################
REM MENU RENDERING
REM ###############################################

:render_menu
REM Avoid emitting control characters (e.g. form feed) when debugging.
if "%DEBUG%"=="1" (
    echo.
) else (
    cls
)
call :print_banner_sep
echo %CYAN%%BOLD%Agentic Coders CLI Installer%NC% %BOLD%v1.19.0%NC%
echo Toggle: %CYAN%skip%NC% -^> %GREEN%install%NC%/%CYAN%upgrade%NC% -^> %RED%remove%NC%  Input: 1,3,5  Enter/P=proceed  Q=quit
call :print_banner_sep
echo.
echo %BOLD%[MENU]%NC%
call :print_sep
echo   #  Tool                           Installed       Latest     Action  Select
call :print_sep
set "HAS_OFFPATH=0"
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call :print_tool %%i
)
if "%HAS_OFFPATH%"=="1" echo   * installed but command not on PATH
call :print_sep
exit /b 0

:print_tool
set "idx=%~1"
set "num= %idx%"
set "num=!num:~-2!"
call set "name=%%NAME_%idx%%%"
call set "name=%%name%%"
call set "inst=%%INST_%idx%%%"
call set "inst=%%inst%%"
call set "lat=%%LAT_%idx%%%"
call set "lat=%%lat%%"
call set "act=%%ACT_%idx%%%"
call set "act=%%act%%"
call set "mgr=%%MGR_%idx%%%"
call set "mgr=%%mgr%%"
call set "onpath=%%ONPATH_%idx%%%"
call set "onpath=%%onpath%%"

REM Map action to display values (ASCII-only markers to avoid mojibake).
if "!act!"=="0" (
    set "actname=skip"
    set "actcol=%CYAN%"
    set "chk=[ ]"
    set "chkcol=%CYAN%"
) else if "!act!"=="1" (
    set "actname=install"
    set "actcol=%GREEN%"
    set "chk=[X]"
    set "chkcol=%GREEN%"
) else if "!act!"=="3" (
    set "actname=upgrade"
    set "actcol=%CYAN%"
    set "chk=[U]"
    set "chkcol=%CYAN%"
) else (
    set "actname=remove"
    set "actcol=%RED%"
    set "chk=[R]"
    set "chkcol=%RED%"
)

REM Force ASCII markers to avoid mojibake in different consoles/code pages.
set "chk=[ ]"
if "!act!"=="1" set "chk=[X]"
if "!act!"=="3" set "chk=[U]"
if "!act!"=="2" set "chk=[R]"

REM Determine installed color
if "!inst!"=="Not Installed" (
    set "instcol=%RED%"
) else if "!inst!"=="!lat!" (
    set "instcol=%GREEN%"
) else (
    set "instcol=%YELLOW%"
)

REM Mark "installed but not on PATH" with a trailing asterisk for npm tools.
if /I "!mgr!"=="npm" (
    if not "!inst!"=="Not Installed" (
        if "!onpath!"=="0" (
            set "inst=!inst!*"
            set "HAS_OFFPATH=1"
        )
    )
)

REM Format and print line with colors (pad first, then apply colors so columns align even with ANSI sequences)
call :pad_right "!name!" 30 NAME_PAD
call :pad_right "!inst!" 13 INST_PAD
call :pad_right "!lat!" 9 LAT_PAD
call :pad_right "!actname!" 7 ACT_PAD

echo  %BOLD%!num!%NC%  !NAME_PAD! !instcol!!INST_PAD!!NC! !LAT_PAD! !actcol!!ACT_PAD!!NC!  !chkcol!!chk!!NC!
exit /b 0

REM ###############################################
REM USER INPUT HANDLING
REM ###############################################

:parse_selection
set "input=%~1"
set "input=%input:,= %"

:parse_loop
for /f "tokens=1*" %%a in ("%input%") do (
    set "token=%%a"
    set "input=%%b"
    call :cycle_selection "!token!"
    if not "!input!"=="" goto parse_loop
)

call :resolve_addon_dependencies
exit /b 0

:resolve_addon_dependencies
set "oh_idx=0"
set "opencode_idx=0"

for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "pkg=%%PKG_%%i%%"
    call set "pkg=%%pkg%%"
    if /I "!pkg!"=="oh-my-opencode" set "oh_idx=%%i"
    if /I "!pkg!"=="@opencode/cli" set "opencode_idx=%%i"
)

if "%oh_idx%"=="0" exit /b 0
if "%opencode_idx%"=="0" exit /b 0

call set "oh_act=%%ACT_%oh_idx%%%"
call set "oh_act=%%oh_act%%"

REM If oh-my-opencode is selected for install or upgrade, ensure @opencode/cli is installed first.
REM (Matches .sh, which fires for both install and upgrade; uses delayed expansion so the
REM values set by `call set` inside the block are read at runtime, not parse time.)
set "oh_wants_dep=0"
if "!oh_act!"=="1" set "oh_wants_dep=1"
if "!oh_act!"=="3" set "oh_wants_dep=1"
if "!oh_wants_dep!"=="1" (
    call set "op_inst=%%INST_%opencode_idx%%%"
    call set "op_inst=%%op_inst%%"
    call set "op_act=%%ACT_%opencode_idx%%%"
    call set "op_act=%%op_act%%"
    if /I "!op_inst!"=="Not Installed" (
        if "!op_act!"=="0" (
            set "ACT_%opencode_idx%=1"
            set "SEL_%opencode_idx%=1"
            echo %BLUE%[INFO]%NC% Auto-selected OpenCode CLI ^(required for oh-my-opencode^)
        )
    )
)
exit /b 0

:cycle_selection
set "num=%~1"
if not defined num goto invalid
echo(!num!| findstr /R "^[0-9][0-9]*$" >nul
if errorlevel 1 goto invalid
set "numVal="
set /a "numVal=num" >nul 2>nul
if not defined numVal goto invalid
if !numVal! LSS 1 goto invalid
if !numVal! GTR %TOOLS_COUNT% goto invalid

set "idx=%numVal%"
call set "cur=%%ACT_%idx%%%"
call set "cur=%%cur%%"
call set "inst=%%INST_%idx%%%"
call set "inst=%%inst%%"
call set "lat=%%LAT_%idx%%%"
call set "lat=%%lat%%"
call set "name=%%NAME_%idx%%%"
call set "name=%%name%%"
call set "update_only=%%UPDATE_ONLY_%idx%%%"
call set "update_only=%%update_only%%"

REM Determine tool state and valid transitions
REM For update-only tools (npm):
REM   - Can only update if outdated, otherwise skip
REM   - Never allow remove
REM For regular tools:
REM   State 1: Not Installed - can only install or skip (no remove)
REM   State 2: Up-to-date (installed == latest) - can only remove or skip (no install)
REM   State 3: Outdated (installed != latest) - can install, update, or remove

set "not_installed=0"
set "up_to_date=0"

if "!inst!"=="Not Installed" (
    set "not_installed=1"
) else if "!inst!"=="!lat!" (
    set "up_to_date=1"
)

REM Handle update-only tools specially
if "!update_only!"=="1" (
    if "!cur!"=="0" (
        REM Currently skip
        if "!not_installed!"=="0" (
            if "!up_to_date!"=="0" (
                REM Outdated: skip -> upgrade (update)
                set "ACT_%idx%=3"
                set "SEL_%idx%=1"
                echo %BLUE%[INFO]%NC% Selected for update: !name!
            ) else (
                REM Up-to-date or not installed: skip remains skip (with message)
                echo %BLUE%[INFO]%NC% !name! is !inst! - no action available
            )
        ) else (
            echo %BLUE%[INFO]%NC% !name! is !inst! - no action available
        )
    ) else (
        REM Currently install -> skip
        set "ACT_%idx%=0"
        set "SEL_%idx%=0"
        echo %BLUE%[INFO]%NC% Deselected: !name!
    )
    exit /b 0
)

REM Regular tools cycle logic
if "!cur!"=="0" (
    REM Currently skip
    if "!not_installed!"=="1" (
        REM Not installed: skip -> install
        set "ACT_%idx%=1"
        set "SEL_%idx%=1"
        echo %BLUE%[INFO]%NC% Selected for install: !name!
    ) else if "!up_to_date!"=="1" (
        REM Up-to-date: skip -> remove
        set "ACT_%idx%=2"
        set "SEL_%idx%=1"
        echo %BLUE%[INFO]%NC% Selected for removal: !name!
    ) else (
        REM Outdated: skip -> upgrade
        set "ACT_%idx%=3"
        set "SEL_%idx%=1"
        echo %BLUE%[INFO]%NC% Selected for update: !name!
    )
) else if "!cur!"=="1" (
    REM Currently install
    if "!not_installed!"=="1" (
        REM Not installed: install -> skip (no remove option)
        set "ACT_%idx%=0"
        set "SEL_%idx%=0"
        echo %BLUE%[INFO]%NC% Deselected: !name!
    ) else (
        REM Installed (outdated): install -> upgrade (matches .sh; unreachable since outdated starts at upgrade)
        set "ACT_%idx%=3"
        set "SEL_%idx%=1"
        echo %BLUE%[INFO]%NC% Selected for update: !name!
    )
) else if "!cur!"=="3" (
    REM Currently upgrade -> remove
    set "ACT_%idx%=2"
    set "SEL_%idx%=1"
    echo %BLUE%[INFO]%NC% Selected for removal: !name!
) else (
    REM Currently remove - always goes to skip
    set "ACT_%idx%=0"
    set "SEL_%idx%=0"
    echo %BLUE%[INFO]%NC% Deselected: !name!
)
exit /b 0

:invalid
echo %RED%[ERROR]%NC% Invalid selection: "%num%" - use numbers 1-%TOOLS_COUNT%
exit /b 1

REM ###############################################
REM ACTION SUMMARY AND CONFIRMATION
REM ###############################################

:display_action_summary
set "install_count=0"
set "upgrade_count=0"
set "remove_count=0"

for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if "!act!"=="1" (
        set /a install_count+=1
    ) else if "!act!"=="3" (
        set /a upgrade_count+=1
    ) else if "!act!"=="2" (
        set /a remove_count+=1
    )
)

echo.
echo %BOLD%[ACTION SUMMARY]%NC%
call :print_sep

if !install_count! GTR 0 (
    echo - Install: !install_count!
    for /L %%i in (1,1,%TOOLS_COUNT%) do (
        call set "act=%%ACT_%%i%%"
        call set "act=%%act%%"
        if "!act!"=="1" (
            call set "pkg=%%PKG_%%i%%"
            call set "pkg=%%pkg%%"
            call set "inst=%%INST_%%i%%"
            call set "lat=%%LAT_%%i%%"
            call set "lat=%%lat%%"
            echo   - !pkg!: !inst! -^> !lat!
        )
    )
)

if !upgrade_count! GTR 0 (
    echo - Upgrade: !upgrade_count!
    for /L %%i in (1,1,%TOOLS_COUNT%) do (
        call set "act=%%ACT_%%i%%"
        call set "act=%%act%%"
        if "!act!"=="3" (
            call set "pkg=%%PKG_%%i%%"
            call set "pkg=%%pkg%%"
            call set "inst=%%INST_%%i%%"
            call set "lat=%%LAT_%%i%%"
            call set "lat=%%lat%%"
            echo   - !pkg!: !inst! -^> !lat!
        )
    )
)

if !remove_count! GTR 0 (
    echo - Remove: !remove_count!
    for /L %%i in (1,1,%TOOLS_COUNT%) do (
        call set "act=%%ACT_%%i%%"
        call set "act=%%act%%"
        if "!act!"=="2" (
            call set "pkg=%%PKG_%%i%%"
            call set "pkg=%%pkg%%"
            call set "inst=%%INST_%%i%%"
            echo   - !pkg!: !inst!
        )
    )
    echo.
    echo %RED%%BOLD%WARNING:%NC% removals cannot be undone.
)
exit /b 0

:show_selected_tools
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if not "!act!"=="0" (
        call set "name=%%NAME_%%i%%"
        call set "name=%%name%%"
        if "!act!"=="1" (
            echo   %GREEN%[INSTALL]%NC% !name!
        ) else if "!act!"=="3" (
            echo   %CYAN%[UPGRADE]%NC% !name!
        ) else if "!act!"=="2" (
            echo   %RED%[REMOVE]%NC% !name!
        )
    )
)
exit /b 0

:confirm_removals
set "has_removals=0"
for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if "!act!"=="2" set "has_removals=1"
)

if "!has_removals!"=="1" (
    if "%AUTO_YES%"=="1" (
        echo %YELLOW%[AUTO-YES]%NC% Proceeding with removals in non-interactive mode
        exit /b 0
    )
    set "response="
    REM Avoid parentheses in prompt text; they can break parsing inside parenthesized blocks.
    set /p response="Proceed with removals? [y/N]: "
    if /I "!response!"=="y" exit /b 0
    if /I "!response!"=="yes" exit /b 0
    echo %YELLOW%[WARNING]%NC% Cancelled by user
    exit /b 1
)
exit /b 0

REM ###############################################
REM DEPENDENCY CHECKS
REM ###############################################

:check_dependencies
set "missing_count=0"

for /L %%i in (1,1,%TOOLS_COUNT%) do (
    call set "act=%%ACT_%%i%%"
    call set "act=%%act%%"
    if not "!act!"=="0" (
        call set "mgr=%%MGR_%%i%%"
        call set "mgr=%%mgr%%"
        call set "name=%%NAME_%%i%%"
        call set "name=%%name%%"
        if "!mgr!"=="uv" (
            where uv >nul 2>nul
            if errorlevel 1 (
                set /a missing_count+=1
                set "missing_!missing_count!=uv (required for !name!^)"
            )
        ) else if "!mgr!"=="npm" (
            call :resolve_npm_toolchain
            if errorlevel 1 (
                set /a missing_count+=1
                set "missing_!missing_count!=npm (required for !name!^)"
            )
        ) else if "!mgr!"=="addon" (
            call :resolve_npm_toolchain
            if errorlevel 1 (
                set /a missing_count+=1
                set "missing_!missing_count!=npm (required for !name!^)"
            )
            where bunx >nul 2>nul
            if errorlevel 1 (
                where npx >nul 2>nul
                if errorlevel 1 (
                    set /a missing_count+=1
                    set "missing_!missing_count!=bunx/npx (required for !name!^)"
                )
            )
        ) else if "!mgr!"=="native" (
            REM Native tools use their own installer, just need curl
            where curl >nul 2>nul
            if errorlevel 1 (
                set /a missing_count+=1
                set "missing_!missing_count!=curl (required for !name!^)"
            )
        )
    )
)

if !missing_count! GTR 0 (
    echo %RED%[ERROR]%NC% Missing required dependencies:
    for /L %%j in (1,1,!missing_count!) do (
        call set "m=%%missing_%%j%%"
        echo   - %RED%!m!%NC%
    )
    echo.
    echo Install missing dependencies:
    echo   %CYAN%uv%NC%:   %YELLOW%https://github.com/astral-sh/uv#installing-uv%NC%
    echo   %CYAN%npm%NC%:   %YELLOW%winget install --id OpenJS.NodeJS.LTS -e --source winget%NC%
    exit /b 1
)
exit /b 0

REM ###############################################
REM INSTALLATION FUNCTIONS
REM ###############################################

:run_installation_steps
set "install_success=0"
set "install_fail=0"
set "upgrade_success=0"
set "upgrade_fail=0"
set "remove_success=0"
set "remove_fail=0"
	
	echo.
	echo %BOLD%[INSTALLATION]%NC%
	call :print_sep
	
	for /L %%i in (1,1,%TOOLS_COUNT%) do (
	    call set "act=%%ACT_%%i%%"
	    call set "act=%%act%%"
    if "!act!"=="1" (
        call :install_tool %%i
        if errorlevel 1 (
            set /a install_fail+=1
        ) else (
            set /a install_success+=1
        )
    ) else if "!act!"=="3" (
        call :install_tool %%i
        if errorlevel 1 (
            set /a upgrade_fail+=1
        ) else (
            set /a upgrade_success+=1
        )
    ) else if "!act!"=="2" (
        call :remove_tool %%i
        if errorlevel 1 (
            set /a remove_fail+=1
        ) else (
            set /a remove_success+=1
        )
	    )
	)

	echo.
	echo %BOLD%[RESULT]%NC%
	call :print_sep
	set /a "fail_total=install_fail+upgrade_fail+remove_fail"
	echo - Installed: !install_success!
	echo - Upgraded:  !upgrade_success!
	echo - Removed:   !remove_success!
	echo - Failed:    !fail_total!
	call :print_sep
	if !install_fail! GTR 0 exit /b 1
	if !upgrade_fail! GTR 0 exit /b 1
	if !remove_fail! GTR 0 exit /b 1
	exit /b 0

:install_tool
		set "idx=%~1"
		call set "name=%%NAME_%idx%%%"
		call set "name=%%name%%"
		call set "mgr=%%MGR_%idx%%%"
		call set "mgr=%%mgr%%"
		call set "pkg=%%PKG_%idx%%%"
		call set "pkg=%%pkg%%"
		call set "inst=%%INST_%idx%%%"
		call set "inst=%%inst%%"
		
		echo.
		echo - !pkg!:
		call :dbg   %BLUE%[DEBUG]%NC% mgr=!mgr! pkg=!pkg! installed=!inst!

	REM Avoid nested parenthesized blocks here; unescaped parentheses from tool output or paths
	REM can break cmd.exe parsing and produce "... was unexpected at this time."
	if /I "!mgr!"=="npm-self" goto install_tool_npm_self
	if /I "!mgr!"=="uv" goto install_tool_uv
	if /I "!mgr!"=="addon" goto install_tool_addon
	if /I "!mgr!"=="native" goto install_tool_native
	goto install_tool_npm

:install_tool_npm_self
		REM npm can only be updated, not installed from scratch
		echo   Updating npm...
		call :resolve_npm_toolchain
		if errorlevel 1 exit /b 1
		REM Install the exact version the menu offered. Asking for the latest
		REM tag instead lets npm resolve a release this node may not satisfy:
		REM the menu can promise 11.18.0 while the tag resolves to 12.0.1 and
		REM the install aborts with EBADENGINE.
		call set "npmself_menu=%%LAT_%idx%%%"
		call set "npmself_menu=%%npmself_menu%%"
		call :npm_install_target "!npmself_menu!" npmself_target
		call :dbg   %BLUE%[DEBUG]%NC% run: "!NPM_BIN!" install -g npm@!npmself_target!
		call "!NPM_BIN!" install -g npm@!npmself_target!
		set "RC=%errorlevel%"
		if "%RC%"=="0" (
			call :resolve_npm_toolchain
			set "NPM_ALLOW_SCRIPTS_READY=0"
		)
		exit /b %RC%

:install_tool_uv
	if /I "!inst!"=="Not Installed" goto install_tool_uv_install
	goto install_tool_uv_update

:install_tool_uv_install
		echo   Installing via uv...
		REM For initial install, do not use --force (recommended method)
		call :dbg   %BLUE%[DEBUG]%NC% run: uv tool install "!pkg!"
		call uv tool install "!pkg!"
		exit /b %errorlevel%

:install_tool_uv_update
		echo   Updating via uv...
		REM Use install --force instead of update to get the latest version
		REM uv tool update only updates within original version constraints
		call :dbg   %BLUE%[DEBUG]%NC% run: uv tool install "!pkg!" --force
		call uv tool install "!pkg!" --force
		exit /b %errorlevel%

:install_tool_addon
	if /I "!pkg!"=="oh-my-opencode" goto install_tool_addon_ohmy
	echo   %RED%[ERROR]%NC% Unknown addon: !pkg!
	exit /b 1

:install_tool_addon_ohmy
	where opencode >nul 2>nul
	if errorlevel 1 (
		echo   %RED%[ERROR]%NC% Cannot install oh-my-opencode: @opencode/cli must be installed first.
		exit /b 1
	)
	REM Being on PATH is not enough: an npm install can leave an opencode that only
	REM prints an error (its install script did not run). `call` returns control to
	REM this file when opencode resolves to opencode.cmd.
	call opencode --version >nul 2>nul
	if errorlevel 1 (
		echo   %RED%[ERROR]%NC% Cannot install oh-my-opencode: @opencode/cli is installed but does not run. Select it for an update first.
		exit /b 1
	)
	if /I "!inst!"=="Not Installed" (
		echo   Installing addon...
		call :install_oh_my_opencode
		exit /b %errorlevel%
	)
	echo   Addon is installed. Upgrading...
	REM Reinstall via bunx to update to latest version and refresh plugin registration
	call :remove_oh_my_opencode
	call :install_oh_my_opencode
	exit /b %errorlevel%

:install_tool_native
	if /I "!pkg!"=="claude-code" goto install_tool_claude
	if /I "!pkg!"=="moai-adk" goto install_tool_moai
	if /I "!pkg!"=="antigravity" goto install_tool_antigravity
	exit /b 0

:install_tool_claude
	set "HAS_NPM_CLAUDE=0"
	call :check_npm_claude_code HAS_NPM_CLAUDE 2>nul
	if "!HAS_NPM_CLAUDE!"=="1" goto install_tool_claude_migrate
	goto install_tool_claude_post_migrate

:install_tool_claude_migrate
		echo   %YELLOW%Detected npm-installed Claude Code ^(deprecated method^)%NC%
		echo   %YELLOW%The npm installation method is deprecated. Migrating to native installer...%NC%
		echo   Removing npm version...
		call :resolve_npm_toolchain
		if errorlevel 1 goto install_tool_claude_migrate_warn
		call :dbg   %BLUE%[DEBUG]%NC% run: "!NPM_BIN!" uninstall -g "@anthropic-ai/claude-code"
		call "!NPM_BIN!" uninstall -g "@anthropic-ai/claude-code" >nul 2>nul
		if errorlevel 1 goto install_tool_claude_migrate_warn
		echo   %GREEN%npm version removed successfully%NC%
		goto install_tool_claude_migrate_done

:install_tool_claude_migrate_warn
	echo   %YELLOW%Warning: Failed to remove npm version, continuing anyway...%NC%

:install_tool_claude_migrate_done
	set "inst=Not Installed"

:install_tool_claude_post_migrate
	if /I "!inst!"=="Not Installed" goto install_tool_claude_install
	goto install_tool_claude_update

:install_tool_claude_install
	echo   Installing Claude Code ^(native installer^)...
	call :dbg   %BLUE%[DEBUG]%NC% run: download_claude_installer
	if exist "%TEMP%\install.cmd" del "%TEMP%\install.cmd" >nul 2>nul
	call :download_claude_installer "%TEMP%\install.cmd"
	if errorlevel 1 exit /b 1
	call :run_cmd_script_isolated "%TEMP%\install.cmd"
	set "RC=%errorlevel%"
	del "%TEMP%\install.cmd" >nul 2>nul
	if %RC% NEQ 0 exit /b %RC%
	call :best_effort_verify_claude_signature "%USERPROFILE%\.local\bin\claude.exe"
	if errorlevel 1 (
		del "%USERPROFILE%\.local\bin\claude.exe" >nul 2>nul
		echo   %RED%[ERROR]%NC% Removed suspect Claude Code binary; install aborted.
		exit /b 1
	)
	exit /b 0

:install_tool_claude_update
	echo   Updating Claude Code...
	call :dbg   %BLUE%[DEBUG]%NC% run: claude update
	call claude update
	if errorlevel 1 goto install_tool_claude_reinstall
	exit /b 0

:install_tool_claude_reinstall
	echo   Update command failed, trying re-install...
	if exist "%TEMP%\install.cmd" del "%TEMP%\install.cmd" >nul 2>nul
	call :download_claude_installer "%TEMP%\install.cmd"
	if errorlevel 1 exit /b 1
	call :run_cmd_script_isolated "%TEMP%\install.cmd"
	set "RC=%errorlevel%"
	del "%TEMP%\install.cmd" >nul 2>nul
	if %RC% NEQ 0 exit /b %RC%
	call :best_effort_verify_claude_signature "%USERPROFILE%\.local\bin\claude.exe"
	if errorlevel 1 (
		del "%USERPROFILE%\.local\bin\claude.exe" >nul 2>nul
		echo   %RED%[ERROR]%NC% Removed suspect Claude Code binary; install aborted.
		exit /b 1
	)
	exit /b 0

:install_tool_antigravity
	if /I "!inst!"=="Not Installed" (
		echo   Installing Antigravity CLI ^(native installer^)...
	) else (
		echo   Updating Antigravity CLI ^(native installer^)...
	)
	call :dbg   %BLUE%[DEBUG]%NC% run: download_antigravity_installer
	if exist "%TEMP%\aginstall.cmd" del "%TEMP%\aginstall.cmd" >nul 2>nul
	call :download_antigravity_installer "%TEMP%\aginstall.cmd"
	if errorlevel 1 exit /b 1
	call :run_cmd_script_isolated "%TEMP%\aginstall.cmd"
	set "RC=%errorlevel%"
	del "%TEMP%\aginstall.cmd" >nul 2>nul
	if %RC% NEQ 0 exit /b %RC%
	exit /b 0

:download_antigravity_installer
set "outfile=%~1"
REM Download Antigravity CLI installer from the official Google source over HTTPS.
REM Integrity: TLS plus the Antigravity installer's own SHA-512 manifest verification.
curl -fsSL --ssl-no-revoke "%ANTIGRAVITY_INSTALL_URL%" -o "%outfile%"
if errorlevel 1 (
    call :confirm_insecure_download "Antigravity CLI installer"
    if errorlevel 1 exit /b 1
    curl -fsSL -k "%ANTIGRAVITY_INSTALL_URL%" -o "%outfile%"
    if errorlevel 1 (
        echo %RED%[ERROR]%NC% Failed to download Antigravity CLI installer
        exit /b 1
    )
)
exit /b 0

REM Run third-party batch installers in a child cmd.exe so they cannot
REM terminate or corrupt the parent installer session.
:run_cmd_script_isolated
if not defined ComSpec set "ComSpec=%SystemRoot%\System32\cmd.exe"
"%ComSpec%" /d /c call "%~1"
exit /b %errorlevel%



REM Install or verify jq (required for moai-adk to safely edit settings.json)
REM Without jq, moai-adk falls back to sed-based JSON editing which corrupts pretty-printed JSON
:install_jq
	call :dbg %BLUE%[DEBUG]%NC% enter install_jq
	echo.
	echo %CYAN%[MOAI DEPENDENCY]%NC% Checking jq ^(JSON processor^)...

	REM Pre-probe WinGet Links directory if jq is not already on PATH
	where jq >nul 2>nul
	if not "!errorlevel!"=="0" (
		if defined LOCALAPPDATA if exist "!LOCALAPPDATA!\Microsoft\WinGet\Links\jq.exe" (
			set "PATH=!LOCALAPPDATA!\Microsoft\WinGet\Links;!PATH!"
		)
	)

	REM Check if jq is already installed
	where jq >nul 2>nul
	if "!errorlevel!"=="0" (
		set "JQ_VER="
		for /f "delims=" %%v in ('jq --version 2^>nul') do (
			if not defined JQ_VER set "JQ_VER=%%v"
		)
		if defined JQ_VER (
			echo   %GREEN%[OK]%NC% jq already installed ^(!JQ_VER!^)
		) else (
			echo   %GREEN%[OK]%NC% jq already installed
		)
		exit /b 0
	)

	REM Check if winget is available
	call :check_winget_available
	if not "!errorlevel!"=="0" (
		echo   %YELLOW%[WARNING]%NC% winget not found, cannot install jq
		echo   %YELLOW%[WARNING]%NC% Without jq, moai-adk may corrupt %%USERPROFILE%%\.claude\settings.json
		echo   %YELLOW%Please install manually: winget install --id jqlang.jq -e --source winget%NC%
		exit /b 0
	)

	REM Install jq via winget
	call :winget_extra_flags
	echo   %BLUE%[INFO]%NC% Installing jq via winget...
	echo   %BLUE%[INFO]%NC% ^(jq is required to safely edit Claude Code settings.json^)
	winget install --id jqlang.jq -e --source winget --accept-package-agreements --accept-source-agreements !WG_EXTRA_FLAGS! >nul 2>nul
	set "WG_RC=!errorlevel!"
	call :dbg %BLUE%[DEBUG]%NC% winget install jqlang.jq rc=!WG_RC!
	set "WG_OK=0"
	if "!WG_RC!"=="0" set "WG_OK=1"
	if "!WG_RC!"=="-1978335189" set "WG_OK=1"
	if "!WG_RC!"=="-1978335135" set "WG_OK=1"
	if not "!WG_OK!"=="1" (
		echo   %YELLOW%[WARNING]%NC% Failed to install jq via winget ^(exit code !WG_RC!^)
		echo   %YELLOW%[WARNING]%NC% Without jq, moai-adk may corrupt %%USERPROFILE%%\.claude\settings.json
		echo   %YELLOW%Please install manually: winget install --id jqlang.jq -e --source winget%NC%
		exit /b 0
	)

	REM Refresh PATH and re-probe known location
	call :refresh_path_from_registry
	where jq >nul 2>nul
	if not "!errorlevel!"=="0" (
		if defined LOCALAPPDATA if exist "!LOCALAPPDATA!\Microsoft\WinGet\Links\jq.exe" (
			set "PATH=!LOCALAPPDATA!\Microsoft\WinGet\Links;!PATH!"
		)
	)

	REM Verify installation
	where jq >nul 2>nul
	if "!errorlevel!"=="0" (
		set "JQ_VER="
		for /f "delims=" %%v in ('jq --version 2^>nul') do (
			if not defined JQ_VER set "JQ_VER=%%v"
		)
		if defined JQ_VER (
			echo   %GREEN%[SUCCESS]%NC% jq installed ^(!JQ_VER!^)
		) else (
			echo   %GREEN%[SUCCESS]%NC% jq installed
		)
	) else (
		echo   %YELLOW%[WARNING]%NC% jq installed but command not found in PATH
		echo   %YELLOW%You may need to restart your terminal%NC%
	)
	exit /b 0


REM Install or verify ast-grep (required for MoAI-ADK security scanning)
REM ast-grep provides AST-based code analysis for security and quality scans
:install_ast_grep
	echo.
	echo %CYAN%[MOAI DEPENDENCY]%NC% Checking ast-grep ^(AST-based code analysis^)...

	REM Check if ast-grep is already installed
	where ast-grep >nul 2>nul
	if not errorlevel 1 (
		for /f "delims=" %%v in ('ast-grep --version 2^>nul') do (
			if not "%%v"=="" echo   %GREEN%[OK]%NC% ast-grep already installed ^(%%v^)
		)
		exit /b 0
	)

	REM Check for npm (required for installation)
	call :resolve_npm_toolchain
	if errorlevel 1 (
		echo   %YELLOW%[WARNING]%NC% npm not found, cannot install ast-grep
		echo   %YELLOW%[WARNING]%NC% Without ast-grep, MoAI-ADK security scanning will be disabled
		echo   %YELLOW%Please install manually: npm install -g @ast-grep/cli%NC%
		exit /b 0
	)

	REM Install ast-grep via npm
	echo   %BLUE%[INFO]%NC% Installing ast-grep via npm...
	echo   %BLUE%[INFO]%NC% ^(ast-grep is required for MoAI-ADK security scanning^)
	call :npm_allow_scripts_flag "@ast-grep/cli" NPM_SCRIPTS_FLAG
	call "!NPM_BIN!" install -g !NPM_SCRIPTS_FLAG! @ast-grep/cli >nul 2>nul
	if errorlevel 1 (
		echo   %YELLOW%[WARNING]%NC% Failed to install ast-grep via npm
		echo   %YELLOW%[WARNING]%NC% Without ast-grep, MoAI-ADK security scanning will be disabled
		echo   %YELLOW%Please install manually: npm install -g @ast-grep/cli%NC%
		exit /b 0
	)

	REM Verify installation
	where ast-grep >nul 2>nul
	if not errorlevel 1 (
		for /f "delims=" %%v in ('ast-grep --version 2^>nul') do (
			echo   %GREEN%[SUCCESS]%NC% ast-grep installed ^(%%v^)
		)
	) else (
		echo   %YELLOW%[WARNING]%NC% ast-grep installed but command not found in PATH
		echo   %YELLOW%You may need to restart your terminal%NC%
	)
	exit /b 0

REM Install or verify GitHub CLI (required for moai-adk GitHub integration)
:install_gh_cli
	call :dbg %BLUE%[DEBUG]%NC% enter install_gh_cli
	echo.
	echo %CYAN%[MOAI DEPENDENCY]%NC% Checking GitHub CLI...

	REM Pre-probe standard GitHub CLI install directory if gh is not already on PATH
	where gh >nul 2>nul
	if not "!errorlevel!"=="0" (
		if defined ProgramFiles if exist "!ProgramFiles!\GitHub CLI\gh.exe" (
			set "PATH=!ProgramFiles!\GitHub CLI;!PATH!"
		)
	)

	REM Check if gh is already installed
	where gh >nul 2>nul
	if "!errorlevel!"=="0" (
		set "GH_VER="
		for /f "delims=" %%v in ('gh --version 2^>nul') do (
			if not defined GH_VER set "GH_VER=%%v"
		)
		if defined GH_VER (
			echo   %GREEN%[OK]%NC% GitHub CLI already installed ^(!GH_VER!^)
		) else (
			echo   %GREEN%[OK]%NC% GitHub CLI already installed
		)
		exit /b 0
	)

	REM Check if winget is available
	call :check_winget_available
	if not "!errorlevel!"=="0" (
		echo   %YELLOW%[WARNING]%NC% winget not found, cannot install GitHub CLI
		echo   %YELLOW%Please install manually: winget install --id GitHub.cli -e --source winget%NC%
		exit /b 0
	)

	REM Install gh via winget
	call :winget_extra_flags
	echo   %BLUE%[INFO]%NC% Installing GitHub CLI via winget...
	winget install --id GitHub.cli -e --source winget --accept-package-agreements --accept-source-agreements !WG_EXTRA_FLAGS! >nul 2>nul
	set "WG_RC=!errorlevel!"
	call :dbg %BLUE%[DEBUG]%NC% winget install GitHub.cli rc=!WG_RC!
	set "WG_OK=0"
	if "!WG_RC!"=="0" set "WG_OK=1"
	if "!WG_RC!"=="-1978335189" set "WG_OK=1"
	if "!WG_RC!"=="-1978335135" set "WG_OK=1"
	if not "!WG_OK!"=="1" (
		echo   %YELLOW%[WARNING]%NC% Failed to install GitHub CLI via winget ^(exit code !WG_RC!^)
		echo   %YELLOW%Please install manually: winget install --id GitHub.cli -e --source winget%NC%
		exit /b 0
	)

	REM Refresh PATH and re-probe known location
	call :refresh_path_from_registry
	where gh >nul 2>nul
	if not "!errorlevel!"=="0" (
		if defined ProgramFiles if exist "!ProgramFiles!\GitHub CLI\gh.exe" (
			set "PATH=!ProgramFiles!\GitHub CLI;!PATH!"
		)
	)

	REM Verify installation
	where gh >nul 2>nul
	if "!errorlevel!"=="0" (
		set "GH_VER="
		for /f "delims=" %%v in ('gh --version 2^>nul') do (
			if not defined GH_VER set "GH_VER=%%v"
		)
		if defined GH_VER (
			echo   %GREEN%[SUCCESS]%NC% GitHub CLI installed ^(!GH_VER!^)
		) else (
			echo   %GREEN%[SUCCESS]%NC% GitHub CLI installed
		)
	) else (
		echo   %YELLOW%[WARNING]%NC% GitHub CLI installed but command not found in PATH
		echo   %YELLOW%You may need to restart your terminal%NC%
	)
	exit /b 0

REM Show GitHub CLI authentication reminder
:show_gh_auth_reminder
	echo.
	echo %CYAN%[IMPORTANT]%NC% GitHub CLI Authentication Required
	echo   %YELLOW%Before running moai commands, authenticate with GitHub:%NC%
	echo   %GREEN%gh auth login%NC%
	echo   This will allow moai-adk to interact with GitHub repositories.
	echo.
	exit /b 0

:install_tool_moai
	REM MoAI-ADK requires Claude Code CLI
	where claude >nul 2>nul
	if errorlevel 1 (
		echo %RED%[ERROR]%NC% Claude Code CLI is required for MoAI-ADK. Please install Claude Code CLI first.
		exit /b 1
	)

	set "BEFORE_MOAI_VERSION="
	call :get_installed_native_version "moai-adk" BEFORE_MOAI_VERSION

	REM Install jq dependency for moai-adk (prevents settings.json corruption)
	call :install_jq

	if /I "!inst!"=="Not Installed" (
		echo   Installing MoAI-ADK ^(native installer^)...
	) else (
		echo   Updating MoAI-ADK ^(native installer^)...
	)
	call :dbg   %BLUE%[DEBUG]%NC% run: moai installer
	call :run_moai_installer
	if errorlevel 1 exit /b 1
	set "AFTER_MOAI_VERSION="
	call :get_installed_native_version "moai-adk" AFTER_MOAI_VERSION
	if not defined AFTER_MOAI_VERSION (
		call :find_moai_binary AFTER_MOAI_BIN
		if defined AFTER_MOAI_BIN (
			echo %YELLOW%[WARNING]%NC% MoAI-ADK installed but version could not be detected in this session.
			echo %YELLOW%[WARNING]%NC% Binary detected at "!AFTER_MOAI_BIN!".
			set "AFTER_MOAI_VERSION=Installed"
		) else (
			echo %RED%[ERROR]%NC% MoAI-ADK installer completed but `moai` command is not available.
			exit /b 1
		)
	)
	call :record_moai_install_path
	if errorlevel 1 (
		echo %YELLOW%[WARNING]%NC% MoAI-ADK installed but ownership marker could not be written.
	)
	REM Report the NEWEST moai across all resolvable copies (not the PATH winner,
	REM which may be an older shadow) and offer to remove an older copy that
	REM shadows the freshly-installed one on PATH.
	call :handle_moai_shadow "!inst!" "!BEFORE_MOAI_VERSION!" "!AFTER_MOAI_VERSION!"

	REM Install GitHub CLI dependency for moai-adk
	call :install_gh_cli

	REM Install ast-grep for MoAI-ADK security scanning
	call :install_ast_grep


	REM Show authentication reminder
	call :show_gh_auth_reminder

	exit /b 0

REM ###############################################
REM SHADOWED-OLDER-MOAI DETECTION
REM ###############################################
REM The native MoAI installer writes to a fixed location, but an OLDER moai left
REM at a previous install location can sit EARLIER on PATH and shadow the new one,
REM so `moai` keeps running the stale copy and the naive PATH-winner version check
REM reports a false "version did not change". This routine reports the NEWEST
REM version across all resolvable copies, and offers to remove ONLY a stale copy
REM that shadows a strictly-newer copy on PATH. It never removes the newest copy,
REM never deletes unattended, and never touches a directory or glob.
REM Flat goto-based flow avoids nested parentheses that unescaped ')' in a path
REM could otherwise break (see the note above :install_tool).
REM %~1 = install state before this run ("Not Installed" or a version)
REM %~2 = PATH-winner version observed before this run (may be empty)
REM %~3 = fallback "after" version (used only if enumeration parses nothing)
:handle_moai_shadow
setlocal EnableDelayedExpansion
set "hms_state=%~1"
set "hms_before=%~2"
set "hms_fallback=%~3"

REM --- Enumerate candidate moai binaries (PATH order first, extras last) -----
set "CAND_COUNT=0"
set "WINNER="
for /f "delims=" %%p in ('where moai 2^>nul') do call :hms_add_winner "%%p"
if exist "%LOCALAPPDATA%\Programs\moai\moai.exe" call :hms_add "%LOCALAPPDATA%\Programs\moai\moai.exe"
if defined MOAI_INSTALL_DIR call :hms_add "%MOAI_INSTALL_DIR%\moai.exe"
call :hms_add_marker

REM --- Find newest copy + winner version ------------------------------------
set "NEWEST_PATH="
set "NEWEST_VER="
set "WINNER_VER="
for /L %%i in (1,1,!CAND_COUNT!) do call :hms_scan "!CAND_%%i!"

REM --- Accurate version report (prefer NEWEST across all copies) ------------
set "REPORT_VER=!NEWEST_VER!"
if not defined REPORT_VER set "REPORT_VER=!hms_fallback!"
call :hms_report

REM --- Shadow detection + consent-remove ------------------------------------
call :hms_maybe_shadow
endlocal & exit /b 0

:hms_add_winner
if not defined WINNER set "WINNER=%~1"
call :hms_add "%~1"
exit /b 0

:hms_add
REM Append %~1 to CAND_* if it exists and is not already present (case-insensitive).
if not exist "%~1" exit /b 0
set "hms_new=%~1"
for /L %%j in (1,1,!CAND_COUNT!) do if /I "!CAND_%%j!"=="!hms_new!" exit /b 0
set /a CAND_COUNT+=1
set "CAND_!CAND_COUNT!=!hms_new!"
exit /b 0

:hms_add_marker
if not exist "%MOAI_STATE_FILE%" exit /b 0
set "HMS_MARKER="
set /p HMS_MARKER=<"%MOAI_STATE_FILE%"
if not defined HMS_MARKER exit /b 0
call :hms_add "!HMS_MARKER!"
exit /b 0

:hms_scan
REM %~1 = candidate path. Probe its version and keep the newest seen so far.
set "CV="
call :get_semver_from_command "%~1" "--version" CV
if not defined CV call :get_semver_from_command "%~1" "version" CV
if not defined CV exit /b 0
if defined WINNER if /I "%~1"=="!WINNER!" set "WINNER_VER=!CV!"
if not defined NEWEST_VER goto hms_scan_setnewest
set "HMS_CMP="
call :version_compare_semver "!NEWEST_VER!" "!CV!" HMS_CMP
if /I "!HMS_CMP!"=="update" goto hms_scan_setnewest
exit /b 0
:hms_scan_setnewest
set "NEWEST_PATH=%~1"
set "NEWEST_VER=!CV!"
exit /b 0

:hms_report
REM Preserve the "did not change" warning, but measured against the NEWEST copy
REM -- the point of the fix is that the newest copy DID change even when the
REM (shadowing) PATH winner did not.
if /I "!hms_state!"=="Not Installed" goto hms_report_success
if not defined hms_before goto hms_report_success
if not defined REPORT_VER goto hms_report_success
if /I not "!REPORT_VER!"=="!hms_before!" goto hms_report_success
echo %YELLOW%[WARNING]%NC% MoAI-ADK version did not change after update attempt ^(!REPORT_VER!^)
:hms_report_success
if not defined REPORT_VER set "REPORT_VER=unknown"
echo   %GREEN%[SUCCESS]%NC% Installed/updated moai-adk ^(!REPORT_VER!^)
exit /b 0

:hms_maybe_shadow
REM Fire ONLY when a strictly-newer moai exists at a DIFFERENT path than the winner.
if not defined WINNER exit /b 0
if not defined NEWEST_PATH exit /b 0
if /I "!NEWEST_PATH!"=="!WINNER!" exit /b 0
if not defined WINNER_VER exit /b 0
if not defined NEWEST_VER exit /b 0
set "HMS_CMP="
call :version_compare_semver "!WINNER_VER!" "!NEWEST_VER!" HMS_CMP
if /I not "!HMS_CMP!"=="update" exit /b 0
echo %YELLOW%[WARNING]%NC% moai !NEWEST_VER! is installed at !NEWEST_PATH!, but 'moai' currently runs !WINNER! ^(!WINNER_VER!^). The older copy shadows the new one on your PATH.
if "%AUTO_YES%"=="1" goto hms_shadow_noninteractive
set "HMS_REMOVE=N"
set /p "HMS_REMOVE=  Move the old shadowing copy at !WINNER! aside? [y/N]: "
if /I "!HMS_REMOVE!"=="y" goto hms_shadow_remove
if /I "!HMS_REMOVE!"=="yes" goto hms_shadow_remove
echo   %BLUE%[INFO]%NC% Left the old copy in place. To move it aside later: ren "!WINNER!" "moai.v3-backup.exe"
exit /b 0
:hms_shadow_noninteractive
echo %YELLOW%[WARNING]%NC% Non-interactive mode: not moving the shadow. To move it aside manually: ren "!WINNER!" "moai.v3-backup.exe"
exit /b 0
:hms_shadow_remove
REM Renamed in its own folder, never deleted (the v4 installer applies the same rule to a v3 moai).
set "HMS_STAMP="
for /f "delims=" %%s in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss" 2^>nul') do set "HMS_STAMP=%%s"
if not defined HMS_STAMP set "HMS_STAMP=%RANDOM%%RANDOM%"
for %%f in ("!WINNER!") do set "HMS_ASIDE=%%~nf.v3-backup-!HMS_STAMP!%%~xf"
ren "!WINNER!" "!HMS_ASIDE!" >nul 2>nul
if exist "!WINNER!" goto hms_shadow_remove_failed
echo   %GREEN%[SUCCESS]%NC% Moved old shadowing copy aside ^(nothing deleted^): !WINNER! to !HMS_ASIDE!
echo   %BLUE%[INFO]%NC% To undo: ren "!HMS_ASIDE!" "moai.exe" ^(run it in the same folder^)
set "NEW_WINNER="
for /f "delims=" %%p in ('where moai 2^>nul') do call :hms_set_new_winner "%%p"
if not defined NEW_WINNER goto hms_shadow_removed_nopath
set "NEW_WINNER_VER="
call :get_semver_from_command "!NEW_WINNER!" "--version" NEW_WINNER_VER
if not defined NEW_WINNER_VER set "NEW_WINNER_VER=unknown"
echo   %GREEN%[SUCCESS]%NC% moai now resolves to !NEW_WINNER! ^(!NEW_WINNER_VER!^)
call :record_moai_install_path
exit /b 0
:hms_shadow_removed_nopath
echo %YELLOW%[WARNING]%NC% moai is no longer on PATH after removal; open a new shell or check your PATH.
exit /b 0
:hms_shadow_remove_failed
echo %YELLOW%[WARNING]%NC% Could not move "!WINNER!" aside ^(permission?^). Move it manually: ren "!WINNER!" "moai.v3-backup.exe"
exit /b 0
:hms_set_new_winner
if not defined NEW_WINNER set "NEW_WINNER=%~1"
exit /b 0

:install_tool_npm
	if /I "!inst!"=="Not Installed" goto install_tool_npm_install
	goto install_tool_npm_update

:install_tool_npm_install
		echo   Installing via npm...
		call :resolve_npm_toolchain
		if errorlevel 1 exit /b 1
		call :remove_legacy_opencode_ai
		if errorlevel 1 exit /b 1
		call :npm_allow_scripts_flag "!pkg!" NPM_SCRIPTS_FLAG
		call :dbg   %BLUE%[DEBUG]%NC% run: "!NPM_BIN!" install -g !NPM_SCRIPTS_FLAG! "!pkg!"
		call "!NPM_BIN!" install -g !NPM_SCRIPTS_FLAG! "!pkg!"
		set "RC=%errorlevel%"
		if not "%RC%"=="0" exit /b %RC%
		exit /b 0

:install_tool_npm_update
		echo   Updating via npm...
		call :resolve_npm_toolchain
		if errorlevel 1 exit /b 1
		call :remove_legacy_opencode_ai
		if errorlevel 1 exit /b 1
		call :npm_allow_scripts_flag "!pkg!@latest" NPM_SCRIPTS_FLAG
		call :dbg   %BLUE%[DEBUG]%NC% run: "!NPM_BIN!" install -g !NPM_SCRIPTS_FLAG! "!pkg!@latest"
		call "!NPM_BIN!" install -g !NPM_SCRIPTS_FLAG! "!pkg!@latest"
		set "RC=%errorlevel%"
		if not "%RC%"=="0" exit /b %RC%
		exit /b 0

:remove_legacy_opencode_ai
REM Called by :install_tool_npm_install / :install_tool_npm_update with pkg and
REM NPM_BIN set. @opencode/cli (OpenCode 2.x) replaces opencode-ai (1.x); both
REM ship the opencode bin, so npm refuses to install one next to the other
REM (EEXIST). The legacy package is uninstalled before every @opencode/cli
REM install or update. For a package that is not installed that is a no-op
REM that exits 0 (npm 10.9 through 12.2), so this needs no lookup: it does not
REM depend on :get_installed_npm_version. Other packages are left alone. Exits 1
REM when the uninstall fails.
if /I not "!pkg!"=="@opencode/cli" exit /b 0
echo   Removing any legacy OpenCode 1.x package ^(opencode-ai^)...
call "!NPM_BIN!" uninstall -g opencode-ai
if errorlevel 1 (
	echo   %RED%[ERROR]%NC% Failed to remove a legacy opencode-ai package, so @opencode/cli was not installed or updated: npm would refuse it while both ship the opencode bin. Remove it by hand: npm uninstall -g opencode-ai
	exit /b 1
)
exit /b 0

:install_oh_my_opencode
		REM Check if plugin is already registered
		set "PLUGIN_SPEC="
		call :get_oh_my_opencode_plugin_spec PLUGIN_SPEC
		if defined PLUGIN_SPEC (
			REM Preserve config on update - skip if config exists
			if exist "%USERPROFILE%\.config\opencode\oh-my-opencode.json" (
				echo   oh-my-opencode already installed with existing configuration.
				echo   %GREEN%[SUCCESS]%NC% oh-my-opencode is already installed ^(config preserved^)
				exit /b 0
			)
			echo   oh-my-opencode already registered in opencode.json, skipping install.
			exit /b 0
		)

		REM Build flags with auto-detected provider settings
		call :build_ohmy_flags_auto

		echo   Installing oh-my-opencode plugin...
		set "OHMY_RUNNER="
		where bunx >nul 2>nul
		if not errorlevel 1 set "OHMY_RUNNER=bunx oh-my-opencode install %OHMY_FLAGS%"
		if not defined OHMY_RUNNER (
		    where npx >nul 2>nul
		    if not errorlevel 1 set "OHMY_RUNNER=npx oh-my-opencode install %OHMY_FLAGS%"
		)
		if not defined OHMY_RUNNER (
		    echo   %YELLOW%[WARNING]%NC% Skipping oh-my-opencode: bunx/npx not found
		    exit /b 0
		)
		for /f "tokens=1" %%r in ("%OHMY_RUNNER%") do set "OHMY_EXE=%%r"
		call :dbg   %BLUE%[DEBUG]%NC% run: %OHMY_RUNNER%
		call %OHMY_RUNNER% 2>nul
		if errorlevel 1 (
		    echo   %YELLOW%[WARNING]%NC% oh-my-opencode installer failed ^(command: %OHMY_RUNNER%^)
		    exit /b 1
		)
		REM Verify the plugin was registered
		set "VERIFY_SPEC="
		call :get_oh_my_opencode_plugin_spec VERIFY_SPEC
		if defined VERIFY_SPEC (
		    echo   %GREEN%[SUCCESS]%NC% Installed oh-my-opencode via %OHMY_EXE%
		    exit /b 0
		) else (
		    echo   %YELLOW%[WARNING]%NC% oh-my-opencode ran but plugin not detected in opencode.json
		    echo   %YELLOW%[WARNING]%NC% You may need to register it manually
		    exit /b 1
		)

:build_ohmy_flags_auto
		REM Auto-detect installed tools; build provider flags for oh-my-opencode install
		set "OHMY_FLAGS=--no-tui"

		REM Claude Code
		where claude >nul 2>nul
		if not errorlevel 1 (
			set "OHMY_FLAGS=!OHMY_FLAGS! --claude=yes"
		) else (
			set "OHMY_FLAGS=!OHMY_FLAGS! --claude=no"
		)

		REM OpenAI Codex
		where codex >nul 2>nul
		if not errorlevel 1 (
			set "OHMY_FLAGS=!OHMY_FLAGS! --openai=yes"
		) else (
			set "OHMY_FLAGS=!OHMY_FLAGS! --openai=no"
		)

		REM GitHub Copilot - default to no
		set "OHMY_FLAGS=!OHMY_FLAGS! --copilot=no"

		REM Gemini CLI is retired as an installer tool, but the install command rejects a run without --gemini
		set "OHMY_FLAGS=!OHMY_FLAGS! --gemini=no"

		REM OpenCode Zen - default to no
		set "OHMY_FLAGS=!OHMY_FLAGS! --opencode-zen=no"

		REM ZAI Coding Plan - default to no
		set "OHMY_FLAGS=!OHMY_FLAGS! --zai-coding-plan=no"

		REM Additional documented providers - default to no (user can enable manually)
		set "OHMY_FLAGS=!OHMY_FLAGS! --opencode-go=no --kimi-for-coding=no --vercel-ai-gateway=no"

		echo   %BLUE%[INFO]%NC% Provider flags: %OHMY_FLAGS%
		exit /b 0
	
:remove_tool
	set "idx=%~1"
	call set "name=%%NAME_%idx%%%"
	call set "name=%%name%%"
call set "mgr=%%MGR_%idx%%%"
call set "mgr=%%mgr%%"
call set "pkg=%%PKG_%idx%%%"
call set "pkg=%%pkg%%"
call set "inst=%%INST_%idx%%%"
call set "inst=%%inst%%"

echo.
echo - !pkg!:
call :dbg   %BLUE%[DEBUG]%NC% mgr=!mgr! pkg=!pkg! installed=!inst!

REM Validate tool is installed
if "!inst!"=="Not Installed" (
    echo %RED%[ERROR]%NC% Cannot remove !name!: Not installed
    exit /b 1
)

if /I "!mgr!"=="npm-self" (
    REM npm cannot be removed
    echo %RED%[ERROR]%NC% Cannot remove !name!: npm is a core tool and cannot be removed
    exit /b 1
) else if /I "!mgr!"=="uv" (
    echo   Uninstalling via uv...
    call :dbg   %BLUE%[DEBUG]%NC% run: uv tool uninstall "!pkg!"
    call uv tool uninstall "!pkg!"
    exit /b !errorlevel!
	) else if /I "!mgr!"=="addon" (
	    echo   Removing addon...
	    if /I "!pkg!"=="oh-my-opencode" (
	        call :remove_oh_my_opencode
	        exit /b !errorlevel!
	    )
	    echo %RED%[ERROR]%NC% Unknown addon: !pkg!
	    exit /b 1
) else if /I "!mgr!"=="native" (
    if /I "!pkg!"=="claude-code" (
        echo   Uninstalling native...
        call :dbg   %BLUE%[DEBUG]%NC% remove: %USERPROFILE%\.local\bin\claude.exe
        if exist "%USERPROFILE%\.local\bin\claude.exe" (
            del "%USERPROFILE%\.local\bin\claude.exe" >nul 2>nul
        )
        if exist "%USERPROFILE%\.local\share\claude" (
            rmdir /s /q "%USERPROFILE%\.local\share\claude" >nul 2>nul
        )
        REM Check if removal was successful
        if exist "%USERPROFILE%\.local\bin\claude.exe" (
            echo %RED%[ERROR]%NC% Failed to remove Claude Code binary
            exit /b 1
        )
    ) else if /I "!pkg!"=="moai-adk" (
        echo   Uninstalling native...
        if not exist "%MOAI_STATE_FILE%" (
            echo %RED%[ERROR]%NC% Missing MoAI ownership marker at "%MOAI_STATE_FILE%". Refusing unsafe uninstall.
            exit /b 1
        )
        set "MOAI_TARGET="
        set /p MOAI_TARGET=<"%MOAI_STATE_FILE%"
        if not defined MOAI_TARGET (
            echo %RED%[ERROR]%NC% MoAI ownership marker is empty. Refusing uninstall.
            exit /b 1
        )
        set "REMOVED=0"
        set "FAILED=0"
        if exist "!MOAI_TARGET!" (
            del "!MOAI_TARGET!" >nul 2>nul
            if errorlevel 1 set "FAILED=1"
            if exist "!MOAI_TARGET!" set "FAILED=1"
            if not exist "!MOAI_TARGET!" set "REMOVED=1"
        )
        for /f "delims=" %%p in ('where moai 2^>nul') do (
            if /I "%%p"=="!MOAI_TARGET!" set "FAILED=1"
        )
        del "%MOAI_STATE_FILE%" >nul 2>nul
        if errorlevel 1 set "FAILED=1"
        if "!FAILED!"=="1" (
            echo %RED%[ERROR]%NC% Failed to remove managed MoAI-ADK binary
            exit /b 1
        )
        if "!REMOVED!"=="0" (
            echo %RED%[ERROR]%NC% Managed MoAI-ADK binary was not found at "!MOAI_TARGET!"
            exit /b 1
        )
    ) else if /I "!pkg!"=="antigravity" (
        echo   Uninstalling native...
        REM Windows Antigravity installs to %LOCALAPPDATA%\agy\bin, not the Linux-style ~/.local/bin.
        call :dbg   %BLUE%[DEBUG]%NC% remove: %LOCALAPPDATA%\agy\bin\agy.exe
        if exist "%LOCALAPPDATA%\agy\bin\agy.exe" del "%LOCALAPPDATA%\agy\bin\agy.exe" >nul 2>nul
        if exist "%LOCALAPPDATA%\agy\bin\agy.exe" (
            echo %RED%[ERROR]%NC% Failed to remove Antigravity CLI binary ^(agy.exe^)
            exit /b 1
        )
    )
    exit /b 0
) else (
	    echo   Uninstalling via npm...
	    call :resolve_npm_toolchain
	    if errorlevel 1 exit /b 1
	    call :dbg   %BLUE%[DEBUG]%NC% run: "!NPM_BIN!" uninstall -g "!pkg!"
	    call "!NPM_BIN!" uninstall -g "!pkg!"
	    set "RC=!errorlevel!"
	    REM Invalidate npm cache after uninstall so version refreshes on next run
	    set "NPM_LIST_JSON_READY=0"
	    set "NPM_LIST_JSON_CACHE="
	    exit /b !RC!
)

:remove_oh_my_opencode
    echo   Removing oh-my-opencode plugin...
    set "OHMY_RUNNER="
    where bunx >nul 2>nul
    if not errorlevel 1 set "OHMY_RUNNER=bunx oh-my-opencode uninstall --no-tui"
    if not defined OHMY_RUNNER (
        where npx >nul 2>nul
        if not errorlevel 1 set "OHMY_RUNNER=npx oh-my-opencode uninstall --no-tui"
    )
    if not defined OHMY_RUNNER (
        echo   %YELLOW%[WARNING]%NC% Skipping oh-my-opencode removal: bunx/npx not found
        exit /b 0
    )
    for /f "tokens=1" %%r in ("%OHMY_RUNNER%") do set "OHMY_EXE=%%r"
    call :dbg   %BLUE%[DEBUG]%NC% run: %OHMY_RUNNER%
    call %OHMY_RUNNER% 2>nul
    if errorlevel 1 (
        echo   %YELLOW%[WARNING]%NC% oh-my-opencode removal failed ^(command: %OHMY_RUNNER%^)
        exit /b 1
    ) else (
        echo   %GREEN%[SUCCESS]%NC% Removed oh-my-opencode via %OHMY_EXE%
        exit /b 0
    )

endlocal

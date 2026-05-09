#!/bin/bash
# ============================================================================
# Hermes Agent Android Installer (Termux)
# ============================================================================
# Installs Hermes Agent on Android via Termux with all required patches.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/leecoin06-commits/hermes-agent-android/main/install-android.sh | bash
#
# Or locally:
#   bash install-android.sh
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
REPO_URL="https://github.com/NousResearch/hermes-agent.git"
BRANCH="main"

# ─── Banner ───────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}${BOLD}┌─────────────────────────────────────────────────────────┐"
echo -e "│            ⚕ Hermes Agent — Android Installer          │"
echo -e "├─────────────────────────────────────────────────────────┤"
echo -e "│  Run the self-improving AI agent on your Android phone. │"
echo -e "└─────────────────────────────────────────────────────────┘${NC}"
echo ""

# ─── 1. System Requirements Check ─────────────────────────────────────────
echo -e "${CYAN}→${NC} Step 1/6: Checking system requirements..."

if [ ! -d /data/data/com.termux ]; then
    echo -e "${RED}✗${NC} This installer only works inside Termux on Android."
    echo "  Install Termux from F-Droid: https://f-droid.org/packages/com.termux/"
    exit 1
fi
echo -e "${GREEN}✓${NC} Running inside Termux"

# ─── 2. Install System Packages ────────────────────────────────────────────
echo -e "${CYAN}→${NC} Step 2/6: Installing system packages..."

# Core build tools
pkg install -y clang rust make pkg-config libffi openssl git python nodejs ripgrep ca-certificates curl 2>/dev/null

# psutil (Android wheels not available on PyPI — use Termux package)
pkg install -y python-psutil 2>/dev/null

# ffmpeg (optional — for TTS/voice. May have linking issues on some devices)
pkg install -y ffmpeg 2>/dev/null || echo -e "${YELLOW}⚠${NC} ffmpeg had linking issues (TTS/voice may be affected — non-critical)"

echo -e "${GREEN}✓${NC} System packages installed"

# ─── 3. Clone Hermes ──────────────────────────────────────────────────────
echo -e "${CYAN}→${NC} Step 3/6: Cloning Hermes Agent..."

if [ -d "$HERMES_HOME/hermes-agent" ]; then
    echo -e "${YELLOW}⚠${NC} $HERMES_HOME/hermes-agent already exists, updating..."
    cd "$HERMES_HOME/hermes-agent"
    git pull origin "$BRANCH" 2>/dev/null || true
else
    mkdir -p "$HERMES_HOME"
    git clone --recurse-submodules "$REPO_URL" "$HERMES_HOME/hermes-agent"
fi

cd "$HERMES_HOME/hermes-agent"
echo -e "${GREEN}✓${NC} Repository ready"

# ─── 4. Create Python Virtual Environment ─────────────────────────────────
echo -e "${CYAN}→${NC} Step 4/6: Creating virtual environment..."

python -m venv venv
source venv/bin/activate
pip install --upgrade pip setuptools wheel 2>/dev/null

# Install maturin (needed to build Rust-based packages like pydantic-core)
pip install maturin 2>/dev/null

# Link Termux system psutil into the venv
VENV_SITE=$(python -c "import site; print(site.getsitepackages()[0])")
echo "/data/data/com.termux/files/usr/lib/python3.13/site-packages" > "$VENV_SITE/system-site.pth"

python -c "import psutil; print('psutil', psutil.__version__)" 2>/dev/null && \
    echo -e "${GREEN}✓${NC} psutil available in venv" || \
    echo -e "${RED}✗${NC} psutil not available"

# ─── 5. Apply Android Patches ─────────────────────────────────────────────
echo -e "${CYAN}→${NC} Step 5/6: Applying Android compatibility patches..."

# Patch pyproject.toml — comment out psutil (provided by Termux)
if grep -q '"psutil' pyproject.toml; then
    # Backup original
    cp pyproject.toml pyproject.toml.bak
    sed -i 's/"psutil>=5.9.0,<8",/# "psutil>=5.9.0,<8", # provided by Termux (python-psutil)/' pyproject.toml
    echo -e "${GREEN}✓${NC} pyproject.toml patched for Android psutil"
else
    echo -e "${YELLOW}⚠${NC} pyproject.toml already patched or psutil line not found"
fi

# ─── 6. Install Hermes ────────────────────────────────────────────────────
echo -e "${CYAN}→${NC} Step 6/6: Installing Hermes Agent..."
echo -e "${YELLOW}⚠${NC} This will compile several packages from source (Rust/C)."
echo "  This takes 10–30 minutes on most phones. Please be patient."
echo ""

export ANDROID_API_LEVEL="$(getprop ro.build.version.sdk)"

# First try the termux-all profile (broadest)
if pip install -e '.[termux-all]' -c constraints-termux.txt 2>/dev/null; then
    echo -e "${GREEN}✓${NC} Installed with termux-all profile"
elif pip install -e '.[termux]' -c constraints-termux.txt 2>/dev/null; then
    echo -e "${GREEN}✓${NC} Installed with termux profile"
else
    echo -e "${YELLOW}⚠${NC} Full profiles failed — installing base + Telegram individually..."
    pip install -e '.' -c constraints-termux.txt 2>/dev/null
    pip install python-telegram-bot 2>/dev/null
    echo -e "${GREEN}✓${NC} Installed base + Telegram"
fi

# ─── Final Steps ────────────────────────────────────────────────────────────

# Link hermes into Termux PATH
ln -sf "$HERMES_HOME/hermes-agent/venv/bin/hermes" "$PREFIX/bin/hermes"

echo ""
echo -e "${GREEN}${BOLD}╔═════════════════════════════════════════════════════════╗"
echo -e "║         ✅ Hermes Agent installed successfully!        ║"
echo -e "╚═════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${BOLD}Next steps:${NC}"
echo -e "  1. Run ${CYAN}hermes setup${NC} to configure your API keys and model"
echo -e "  2. Run ${CYAN}hermes model${NC} to choose your LLM provider"
echo -e "  3. Run ${CYAN}hermes${NC} to start chatting via CLI"
echo -e "  4. Run ${CYAN}hermes gateway setup${NC} to configure Telegram"
echo ""
echo -e "  ${BOLD}Docs:${NC} https://github.com/leecoin06-commits/hermes-agent-android"
echo ""

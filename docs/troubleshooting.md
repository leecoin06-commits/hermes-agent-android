# Troubleshooting Guide — Hermes Agent on Android

Common issues when installing or running Hermes Agent on Android / Termux.

---

## Installation Issues

### "platform android is not supported" (psutil)

**Full error:**
```
Getting requirements to build wheel did not run successfully.
platform android is not supported
```

**Cause:** The Python `psutil` package explicitly rejects Android in its build configuration. PyPI does not provide prebuilt Android wheels for psutil.

**Solution:** Use Termux's native `python-psutil` package instead:

```bash
pkg install python-psutil
```

Then link it into the Hermes venv:

```bash
cd ~/.hermes/hermes-agent
source venv/bin/activate
VENV_SITE=$(python -c "import site; print(site.getsitepackages()[0])")
echo "/data/data/com.termux/files/usr/lib/python3.13/site-packages" > "$VENV_SITE/system-site.pth"
```

And patch `pyproject.toml`:

```bash
sed -i 's/"psutil>=5.9.0,<8",/# "psutil>=5.9.0,<8",/' pyproject.toml
```

---

### "No module named 'maturin'"

**Error:**
```
pip._vendor.pyproject_hooks._impl.BackendUnavailable: Cannot import 'maturin'
```

**Solution:**
```bash
source venv/bin/activate
pip install maturin
```

---

### Build Hangs During Compilation

The first installation compiles several packages from source (Rust/C). This is CPU-intensive and may appear to "hang" at:

- `Building wheel for pydantic-core` — Takes 5–10 minutes (Rust compilation)
- `Building wheel for cryptography` — Takes 2–5 minutes
- `Building wheel for uvloop` — Takes 2–3 minutes

**Check if it's actually running:**
```bash
# In another Termux session
ps -ef | grep rustc
ps -ef | grep cargo
```

If `rustc` or `cargo` appear, compilation is in progress. Wait.

**If it genuinely hangs (>30 min with no progress):**
```bash
# Kill the pip process and try with fewer parallel jobs
export CARGO_BUILD_JOBS=1
pip install -e '.[termux]' -c constraints-termux.txt
```

---

### Build Failures ("error: linker `cc` not found")

**Solution:** Install the build toolchain:
```bash
pkg install clang make pkg-config binutils
```

---

## Runtime Issues

### "hermes: command not found"

**Solution:**
```bash
ln -sf ~/.hermes/hermes-agent/venv/bin/hermes $PREFIX/bin/hermes
hash -r
hermes version
```

---

### Telegram Gateway: "409 Conflict"

**Full error:**
```
telegram.error.Conflict: HTTP 409 Conflict — terminated by other getUpdates request
```

**Cause:** Two processes are polling the same Telegram bot token.

**Solution:** Use separate bot tokens for each agent:
1. Create a new bot via [@BotFather](https://t.me/BotFather)
2. Configure Hermes with the new token: `hermes gateway setup`
3. Keep OpenClaw on its existing token (or vice versa)

---

### Gateway Process Gets Killed by Android

Android aggressively kills background processes to save battery.

**Solutions:**

**A. Wake Lock (Termux)**
```bash
termux-wake-lock
```

**B. Disable battery optimization for Termux**
- Settings → Apps → Termux → Battery → Unrestricted

**C. Use Termux:Boot for auto-restart**
```bash
pkg install termux-boot
# Create ~/.termux/boot/start-hermes
mkdir -p ~/.termux/boot
echo '#!/data/data/com.termux/files/usr/bin/sh' > ~/.termux/boot/start-hermes
echo 'termux-wake-lock' >> ~/.termux/boot/start-hermes
echo 'hermes gateway run &' >> ~/.termux/boot/start-hermes
chmod +x ~/.termux/boot/start-hermes
```

---

### SSL / Certificate Errors

**Error:**
```
ssl.SSLCertVerificationError: certificate verify failed
```

**Solution:**
```bash
pkg install ca-certificates
pip install --upgrade certifi
```

---

### "CANNOT LINK EXECUTABLE ffmpeg"

**Impact:** TTS/voice conversion won't work. Agent core + Telegram messaging work fine.

**Solution:**
```bash
pkg upgrade
dpkg --remove --force-depends ffmpeg
pkg install ffmpeg
```

If it still fails, this is a known Termux packaging issue. Track progress at: https://github.com/termux/termux-packages/issues

---

### Out of Memory During Compilation

If your phone has ≤3GB RAM, compilation may fail with OOM.

**Solutions:**
1. Close all other apps before installing
2. Reduce parallel jobs:
   ```bash
   export CARGO_BUILD_JOBS=1
   export MAKEFLAGS="-j1"
   ```
3. Add swap space:
   ```bash
   # This is advanced — only if comfortable
   dd if=/dev/zero of=$PREFIX/var/swapfile bs=1M count=2048
   mkswap $PREFIX/var/swapfile
   swapon $PREFIX/var/swapfile
   ```

---

### Storage Space Runs Out

Hermes Agent + dependencies use ~2–3 GB.

**Check space:**
```bash
df -h /data/data/com.termux/files/home
```

**Free space:**
```bash
# Clean pip cache
pip cache purge
# Clean apt cache
pkg clean
# Remove unused packages
pkg autoclean
```

---

## Still Stuck?

1. Run `hermes doctor` and check the output
2. Collect diagnostic info:
   ```bash
   termux-info > /tmp/termux-info.txt
   hermes doctor > /tmp/hermes-doctor.txt
   python --version
   pip --version
   rustc --version
   ```
3. Open an issue: https://github.com/leecoin06-commits/hermes-agent-android/issues

Include:
- Your Android version
- Device model
- The full error output
- `termux-info` output

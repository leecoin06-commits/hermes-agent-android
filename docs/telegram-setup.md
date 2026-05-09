# Telegram Bot Setup for Hermes Agent on Android

Guide to configuring Telegram messaging for Hermes Agent on Android.

---

## Overview

Hermes Agent can communicate with you through Telegram. You interact with your AI agent just like you'd chat with a person — send messages, voice notes, images, and receive agent responses directly in Telegram.

---

## Step 1: Create a Telegram Bot

1. Open Telegram and search for [@BotFather](https://t.me/BotFather)
2. Send `/newbot`
3. Choose a name for your bot (e.g., "My Hermes AI")
4. Choose a username for your bot (must end in `bot`, e.g., `MyHermesAI_bot`)
5. Save the **bot token** you receive — it looks like: `1234567890:ABCdefGHIjklMNOpqrsTUVwxyz`

⚠️ **Keep this token secret!** Anyone with the token can control your bot.

---

## Step 2: Get Your Telegram User ID

You need your Telegram user ID to restrict bot access to only you:

1. Send a message to [@userinfobot](https://t.me/userinfobot)
2. It will reply with your ID (e.g., `327182644`)
3. Note this ID for configuration

---

## Step 3: Configure Hermes

```bash
hermes gateway setup
```

Follow the prompts:
- Select **Telegram** as the messaging platform
- Enter your bot token
- Enter your Telegram user ID for DM allowlisting

Or configure manually by editing `~/.hermes/.env`:

```env
TELEGRAM_BOT_TOKEN=1234567890:ABCdefGHIjklMNOpqrsTUVwxyz
TELEGRAM_ALLOWED_USERS=327182644
```

---

## Step 4: Start the Gateway

```bash
hermes gateway run
```

You should see:
```
Gateway starting...
Telegram bot connected: @YourBotName
Listening for messages...
```

---

## Step 5: Test the Connection

1. Open Telegram
2. Find your bot by the username you chose
3. Send `/start`
4. You should receive a welcome reply from Hermes

---

## Step 6: Keep It Running (Optional)

### Method A: Termux Wake Lock

Prevent Android from killing the process:

```bash
termux-wake-lock
```

### Method B: Run in Background

```bash
hermes gateway run &
```

The `&` sends the process to the background. To bring it back: `fg`.

### Method C: Auto-start on Boot

```bash
pkg install termux-boot
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/start-hermes-gateway << 'EOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sleep 10
nohup hermes gateway run > /data/data/com.termux/files/home/.hermes/logs/gateway.log 2>&1 &
EOF
chmod +x ~/.termux/boot/start-hermes-gateway
```

The gateway will now start automatically when your phone boots.

---

## Coexisting with OpenClaw

If you have **OpenClaw** also connected to Telegram:

1. Create a **separate bot** via @BotFather (different token)
2. Give Hermes one token, OpenClaw the other
3. Both agents run simultaneously — no conflicts

| Agent | Bot Username | Setup |
|-------|-------------|-------|
| Hermes Agent | `@MyHermesAI_bot` | `hermes gateway setup` |
| OpenClaw | `@OpenClawBot_bot` | Configured in OpenClaw config |

Each sends/receives independently through its own bot.

---

## Commands You Can Use on Telegram

Once connected, you can send these to your bot:

| Command | Action |
|---------|--------|
| `/start` | Start conversation |
| `/new` | Start fresh conversation |
| `/reset` | Reset conversation context |
| `/model [name]` | Switch LLM model |
| `/usage` | Check token usage |
| `/compress` | Compress conversation context |
| `/skills` | List available skills |

Just start chatting normally — the agent understands natural language. No commands needed for regular conversation.

---

## Troubleshooting

### Bot doesn't respond

1. Check the gateway is running: `hermes gateway status`
2. Check the bot token is correct
3. Check you're sending from an allowed user ID
4. Check Telegram bot API status: https://core.telegram.org/bots/api

### "409 Conflict" error

You're running two processes with the same bot token. Use separate tokens (see "Coexisting with OpenClaw" above).

### Gateway stops after a few minutes

Android is killing the background process. Use `termux-wake-lock` and disable battery optimization for Termux.

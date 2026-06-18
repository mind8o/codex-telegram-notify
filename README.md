# Codex Telegram Notify

Small local helper project for optional Telegram notifications from Codex through a dedicated Telegram bot.

The project is intentionally simple:

- One explicit trigger for Codex: `@notify`.
- One short notification at the end of the current Codex run.
- Fixed default messages such as `Done.` or `Failed. See Codex thread.`
- No logs, no secrets, no long summaries.

This keeps token use low and avoids ambiguous natural-language notification rules. Codex does not need to reason about many notification modes; if `@notify` is present, it sends one concise outcome message when the run ends. If `@notify` is absent, it sends nothing.

## Command

The primary supported command is the Windows PowerShell script:

```powershell
.\notify.ps1 "Short message here"
```

It sends a Telegram message using the Telegram Bot API `sendMessage` method.

An optional Bash version is included for macOS or Linux:

```bash
./notify.sh "Short message here"
```

PowerShell on Windows is the primary supported option.

## Security

Do not hardcode secrets. Do not commit tokens, chat IDs, `.env` files, local secret files, credentials, or private keys.

The script reads configuration from environment variables:

- `TELEGRAM_BOT_TOKEN`: Telegram bot token. Treat as sensitive.
- `TELEGRAM_CHAT_ID`: Target chat ID. Treat as local configuration.

The PowerShell script checks process, user, and machine environment variables. It does not print the bot token.

Notifications should be short and simple. Do not include full logs, secrets, credentials, private keys, or private data in notification text.

## Telegram Bot Setup

Create a dedicated Telegram bot:

1. Open Telegram and start a chat with `@BotFather`.
2. Send `/newbot`.
3. Follow BotFather's prompts to choose a display name and username.
4. Copy the bot token BotFather gives you. Treat it as a secret.
5. Open a chat with your new bot and send it a first message, such as `hello`.

The bot cannot send you messages until you have started a chat with it.

After setting `TELEGRAM_BOT_TOKEN`, retrieve your chat ID with:

```powershell
Invoke-RestMethod `
  -Uri "https://api.telegram.org/bot$env:TELEGRAM_BOT_TOKEN/getUpdates" `
  -Method Get
```

Look in the response for:

```text
message.chat.id
```

Use that value as `TELEGRAM_CHAT_ID`.

If no update appears, send another message to the bot in Telegram and run the `getUpdates` command again. Do not paste the bot token, chat ID, or full API response into commits, logs, or public issues.

## Windows PowerShell Setup

Persistent user environment variables:

```powershell
setx TELEGRAM_BOT_TOKEN "your_token_here"
setx TELEGRAM_CHAT_ID "your_chat_id_here"
```

Open a new PowerShell session after using `setx`.

Current PowerShell session only:

```powershell
$env:TELEGRAM_BOT_TOKEN="your_token_here"
$env:TELEGRAM_CHAT_ID="your_chat_id_here"
```

Codex may run as a sandboxed Windows user. If user-level variables are not visible to Codex, machine-level variables can be used, but they are less private because they are available machine-wide.

Machine-level environment variables, from an elevated PowerShell:

```powershell
[Environment]::SetEnvironmentVariable("TELEGRAM_BOT_TOKEN", $env:TELEGRAM_BOT_TOKEN, "Machine")
[Environment]::SetEnvironmentVariable("TELEGRAM_CHAT_ID", $env:TELEGRAM_CHAT_ID, "Machine")
```

Restart Codex after setting machine-level variables. This lets Codex's sandboxed PowerShell read the values without copying secrets into the project.

## Test

From this project directory, run:

```powershell
.\notify.ps1 "Test notification from Codex"
```

If either required environment variable is missing, the script exits with a clear error.

## Use From Codex

Future Codex sessions can use the installed `telegram-notify` skill. In prompts, use:

```text
@notify
```

Examples:

```text
Run the tests and fix what breaks. @notify
```

```text
Refactor this module carefully. @notify
```

The skill sends one final outcome notification. Default messages are:

- `Done.`
- `Failed. See Codex thread.`
- `Blocked. See Codex thread.`
- `Approval needed. See Codex thread.`

Do not use Telegram notifications automatically. No `@notify`, no notification.

## Codex Sandbox Network Access

Codex may block network access by default. In this environment, a normal sandboxed Telegram API call can fail before the script reaches Telegram, then succeed when rerun with network permission.

To avoid spending an extra failed command run, Codex should use network permission on the first notification attempt when `@notify` was explicitly requested.

This does not weaken the opt-in rule: no `@notify`, no notification. It only avoids a predictable sandbox failure after notification has already been requested.

The script cannot grant network permission to itself; that permission belongs to the Codex runtime.

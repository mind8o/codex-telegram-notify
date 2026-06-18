# Codex Telegram notification capability

Use Telegram notifications only when the user includes `@notify`.

At the end of the current Codex run, send one short outcome message:

- Success: `Done.`
- Failure: `Failed. See Codex thread.`
- Blocked: `Blocked. See Codex thread.`
- Approval needed: `Approval needed. See Codex thread.`

Run:

```powershell
.\notify.ps1 "<message>"
```

Rules:

1. No `@notify`, no notification.
2. Do not notify automatically.
3. Keep messages under 300 characters.
4. Do not include secrets, tokens, private keys, credentials, private data, or full logs.
5. Because Codex sandboxing can block Telegram network calls, use network permission on the first notification attempt when `@notify` was explicitly requested.

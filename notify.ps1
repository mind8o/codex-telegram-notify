param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$MessageParts
)

$ErrorActionPreference = "Stop"

$botToken = $env:TELEGRAM_BOT_TOKEN
if (-not $botToken) {
    $botToken = [Environment]::GetEnvironmentVariable("TELEGRAM_BOT_TOKEN", "User")
}
if (-not $botToken) {
    $botToken = [Environment]::GetEnvironmentVariable("TELEGRAM_BOT_TOKEN", "Machine")
}

$chatId = $env:TELEGRAM_CHAT_ID
if (-not $chatId) {
    $chatId = [Environment]::GetEnvironmentVariable("TELEGRAM_CHAT_ID", "User")
}
if (-not $chatId) {
    $chatId = [Environment]::GetEnvironmentVariable("TELEGRAM_CHAT_ID", "Machine")
}

if (-not $botToken) {
    Write-Error "TELEGRAM_BOT_TOKEN is not set. Set it in your environment before running notify.ps1."
    exit 1
}

if (-not $chatId) {
    Write-Error "TELEGRAM_CHAT_ID is not set. Set it in your environment before running notify.ps1."
    exit 1
}

if (-not $MessageParts -or $MessageParts.Count -eq 0) {
    Write-Error 'No message provided. Usage: .\notify.ps1 "Short message here"'
    exit 1
}

$message = ($MessageParts -join " ").Trim()

if (-not $message) {
    Write-Error 'No message provided. Usage: .\notify.ps1 "Short message here"'
    exit 1
}

$uri = "https://api.telegram.org/bot$botToken/sendMessage"
$body = @{
    chat_id = $chatId
    text    = $message
}

try {
    Invoke-RestMethod -Method Post -Uri $uri -Body $body | Out-Null
    Write-Host "Notification sent."
}
catch {
    $errorText = $_.Exception.Message

    if ($errorText -match "socket|network|forbidden|permission|access") {
        Write-Error "Failed to send Telegram notification. Network access may be blocked by the current shell or sandbox. In Codex, rerun this command with network permission if explicitly requested."
        exit 1
    }

    Write-Error "Failed to send Telegram notification. Check bot configuration, chat ID, and network access."
    exit 1
}

#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${TELEGRAM_BOT_TOKEN:-}" ]]; then
  echo "TELEGRAM_BOT_TOKEN is not set. Set it in your environment before running notify.sh." >&2
  exit 1
fi

if [[ -z "${TELEGRAM_CHAT_ID:-}" ]]; then
  echo "TELEGRAM_CHAT_ID is not set. Set it in your environment before running notify.sh." >&2
  exit 1
fi

if [[ "$#" -eq 0 ]]; then
  echo 'No message provided. Usage: ./notify.sh "Short message here"' >&2
  exit 1
fi

message="$*"

if [[ -z "${message// }" ]]; then
  echo 'No message provided. Usage: ./notify.sh "Short message here"' >&2
  exit 1
fi

curl --fail --silent --show-error \
  --request POST \
  --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
  --data-urlencode "text=${message}" \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" >/dev/null

echo "Notification sent."

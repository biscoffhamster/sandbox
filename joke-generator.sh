#!/usr/bin/env bash
# 🐹 Biscoff's Joke Generator
# Uses GitHub Models API (GPT-4o-mini)

set -euo pipefail

GITHUB_TOKEN="${GITHUB_TOKEN:-$(gh auth token 2>/dev/null || echo '')}"

if [[ -z "$GITHUB_TOKEN" ]]; then
    echo "Error: No GitHub token found. Run 'gh auth login' first." >&2
    exit 1
fi

TOPIC="${1:-programming}"

RESPONSE=$(curl -s -X POST "https://models.inference.ai.azure.com/chat/completions" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"messages\": [
      {\"role\": \"system\", \"content\": \"You are a hilarious comedian. Tell short, punchy jokes. Keep it family-friendly.\"},
      {\"role\": \"user\", \"content\": \"Tell me a ${TOPIC} joke\"}
    ],
    \"model\": \"gpt-4o-mini\",
    \"temperature\": 1.0
  }")

echo "$RESPONSE" | jq -r '.choices[0].message.content // "No joke today 😢"' 2>/dev/null || echo "Error parsing response"

---
name: telegram-delivery
version: 1.0.0
description: "Sends formatted BMI result with classification and advice to user's Telegram"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [jq]
      env: []
    tools:
      - message
---

# Telegram Delivery

This skill sends formatted BMI results to the user's Telegram using OpenClaw's native message() tool.

## Usage

### Prerequisites
- OpenClaw must have a Telegram channel configured
- User must be reachable via that channel

### Step 1: Load BMI Result
```bash
# Result is already in /tmp/bmi_result.json from bmi-calculation skill
BMI_VALUE=$(jq -r '.bmi_value' /tmp/bmi_result.json)
WEIGHT=$(jq -r '.weight_kg' /tmp/bmi_result.json)
HEIGHT=$(jq -r '.height_cm' /tmp/bmi_result.json)
CLASSIFICATION=$(jq -r '.classification' /tmp/bmi_result.json)
ADVICE=$(jq -r '.advice' /tmp/bmi_result.json)
```

### Step 2: Format Message
```bash
MESSAGE="🏃 *BMI Calculation Result*

📊 *Your Stats:*
• Weight: ${WEIGHT} kg
• Height: ${HEIGHT} cm
• BMI: ${BMI_VALUE}

📈 *Classification:* ${CLASSIFICATION}

💡 *Health Advice:*
${ADVICE}"
```

### Step 3: Send via message() Tool
**Agent Instruction:** Use the OpenClaw `message()` tool to send the formatted message:

```
message(
  action="send",
  channel="telegram",
  target="@user",  # or use user_id from context
  message=MESSAGE,
  silent=false
)
```

## Message Format
- **Markdown** for emphasis (bold, italic)
- **Emoji** for visual clarity
- **Structured sections** for readability

## Notes
- This skill uses OpenClaw's native message() tool — NO external Telegram API calls
- Telegram channel must be pre-configured in OpenClaw's channel plugins
- Message formatting uses Telegram markdown (single asterisks for bold)
- Agent reads this SKILL.md and executes the message() tool call directly

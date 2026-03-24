# Build Manifest — BMI Calculator Agent

**Generated:** 2026-03-24 11:52 UTC  
**Builder:** OpenClaw Agent Factory (builder subagent)  
**Generation Mode:** openclaw-native  
**System Name:** bmi-calculator-agent

---

## Generation Summary

### Skill Graph

| Skill | Type | Description | Status |
|-------|------|-------------|--------|
| data-ingestion-openclaw | data_ingestion | Handles all data reads/writes, stores BMI history | ✅ always_included |
| bmi-calculation | native_tool (exec) | Calculates BMI, classifies per WHO, generates advice | ✅ approved |
| telegram-delivery | native_tool (message) | Sends formatted results to Telegram | ✅ approved |

### Dependencies

```
data-ingestion-openclaw → bmi-calculation → telegram-delivery
```

### Generated Files

**Core Config:**
- ✅ `openclaw.json` — Agent configuration
- ✅ `result-schema.yml` — Data contract (metrics + narratives)
- ✅ `.env.example` — Environment template
- ✅ `.gitignore`

**Skills:**
- ✅ `skills/data-ingestion-openclaw/SKILL.md` — Data service integration
- ✅ `skills/bmi-calculation/SKILL.md` — BMI calculation with inline Python
- ✅ `skills/telegram-delivery/SKILL.md` — Message tool integration

**Workspace:**
- ✅ `workspace/SOUL.md` — Persona & workflow orchestration
- ✅ `workspace/IDENTITY.md` — Agent identity

**Helper Scripts:**
- ✅ `check-environment.sh` — Environment validator (executable)
- ✅ `install-dependencies.sh` — Dependency installer (executable)
- ✅ `test-workflow.sh` — Workflow tester (executable)

**Documentation:**
- ✅ `README.md` — Deployment guide
- ✅ `BUILD_MANIFEST.md` — This file

---

## Data Schema

### result_metrics

| Metric | Unit | Type | Source |
|--------|------|------|--------|
| bmi_value | kg/m² | float | bmi-calculation |
| weight_kg | kg | float | bmi-calculation |
| height_cm | cm | float | bmi-calculation |

### result_narratives

| Type | Format | Source |
|------|--------|--------|
| bmi_classification | text (WHO category) | bmi-calculation |
| health_advice | text (recommendations) | bmi-calculation |

---

## Validation Checklist

- ✅ All skills have SKILL.md with YAML frontmatter
- ✅ Data-ingestion skill included with correct env vars
- ✅ result-schema.yml matches approved data schema
- ✅ Helper scripts are executable and functional
- ✅ README includes deployment instructions
- ✅ Skills use inline exec commands (no separate run.py)
- ✅ Message tool documented (no stub Telegram API calls)
- ✅ SOUL.md includes workflow orchestration logic
- ✅ All env vars documented in .env.example

---

## Next Steps

1. **Tester Agent:** Validate schema provisioning, test workflow execution
2. **Deployer Agent:** Push to GitHub, provision Daytona sandbox
3. **User:** Deploy to OpenClaw instance, test with real input

---

**Builder subagent completed successfully.**

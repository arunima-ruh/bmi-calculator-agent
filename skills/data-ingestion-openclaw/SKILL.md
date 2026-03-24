---
name: data-ingestion-openclaw
version: 1.0.0
description: "Handles all data reads/writes for the system, stores BMI history"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [curl, jq]
      env: [DATA_INGESTION_BASE_URL, DATA_INGESTION_ORG_ID, DATA_INGESTION_AGENT_ID]
---

# Data Ingestion Service Integration

This skill provides read/write access to the multi-tenant data-ingestion service.

## Service Info
- Endpoint: `${DATA_INGESTION_BASE_URL}`
- Multi-tenant PostgreSQL with schema isolation
- Auto-provisioning on first write (if configured)

## Usage

### Check Schema Provisioning
```bash
curl -s "${DATA_INGESTION_BASE_URL}/data/provision/status?agent_id=${DATA_INGESTION_AGENT_ID}" | jq .
```

### Write Metrics
```bash
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "metric_name": "bmi_value",
    "metric_value": 22.9,
    "unit": "kg/m²",
    "context": {"weight_kg": 70, "height_cm": 175}
  }'
```

### Write Narratives
```bash
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "narrative_type": "bmi_classification",
    "narrative_text": "Normal weight"
  }'
```

### Query History
```bash
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/query" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "table": "result_metrics",
    "filters": {"metric_name": "bmi_value"},
    "limit": 10,
    "order_by": "created_at DESC"
  }' | jq .
```

## Notes
- Service runs on Render free tier → cold starts ~30-60s after inactivity
- All writes are upsert-safe (idempotent)
- Schema auto-provisions on first write if `auto_provision: true` in result-schema.yml

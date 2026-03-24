---
name: bmi-calculation
version: 1.0.0
description: "Calculates BMI from weight/height (metric), applies WHO classification, generates health advice"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [curl, jq, python3]
      env: [DATA_INGESTION_BASE_URL, DATA_INGESTION_ORG_ID, DATA_INGESTION_AGENT_ID, RUN_ID]
---

# BMI Calculation & Classification

This skill calculates BMI from metric inputs, classifies per WHO guidelines, and writes results to the data-ingestion service.

## Usage

### Input Parameters
- `weight_kg`: Weight in kilograms (20-300)
- `height_cm`: Height in centimeters (50-250)
- `RUN_ID`: Unique run identifier (auto-generated)

### Step 1: Calculate BMI and Generate Classification
```bash
python3 -c '
import sys, json, os

# Get inputs
weight_kg = float(os.getenv("WEIGHT_KG"))
height_cm = float(os.getenv("HEIGHT_CM"))
run_id = os.getenv("RUN_ID")

# Validate
if not (20 <= weight_kg <= 300):
    print(json.dumps({"error": "Weight must be 20-300 kg"}))
    sys.exit(1)
if not (50 <= height_cm <= 250):
    print(json.dumps({"error": "Height must be 50-250 cm"}))
    sys.exit(1)

# Calculate BMI
height_m = height_cm / 100
bmi = weight_kg / (height_m ** 2)

# WHO Classification
if bmi < 18.5:
    classification = "Underweight"
    advice = "Consider consulting a healthcare provider about balanced nutrition to reach a healthy weight."
elif 18.5 <= bmi < 25:
    classification = "Normal weight"
    advice = "Great! Keep maintaining your healthy lifestyle with balanced diet and regular physical activity."
elif 25 <= bmi < 30:
    classification = "Overweight"
    advice = "Consider gradual weight management through portion control and increased physical activity. Consult a healthcare provider for personalized guidance."
else:
    classification = "Obese"
    advice = "We recommend consulting a healthcare professional for a comprehensive health assessment and personalized weight management plan."

# Add disclaimer
advice += " Note: BMI is one indicator among many. Consult a healthcare professional for personalized advice."

result = {
    "bmi_value": round(bmi, 1),
    "weight_kg": weight_kg,
    "height_cm": height_cm,
    "classification": classification,
    "advice": advice,
    "run_id": run_id
}

print(json.dumps(result))
' > /tmp/bmi_result.json

cat /tmp/bmi_result.json
```

### Step 2: Write Metrics to Data Ingestion Service
```bash
BMI_VALUE=$(jq -r '.bmi_value' /tmp/bmi_result.json)
WEIGHT=$(jq -r '.weight_kg' /tmp/bmi_result.json)
HEIGHT=$(jq -r '.height_cm' /tmp/bmi_result.json)

# Write BMI value
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "metric_name": "bmi_value",
    "metric_value": '"${BMI_VALUE}"',
    "unit": "kg/m²",
    "context": {"weight_kg": '"${WEIGHT}"', "height_cm": '"${HEIGHT}"'}
  }'

# Write weight
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "metric_name": "weight_kg",
    "metric_value": '"${WEIGHT}"',
    "unit": "kg"
  }'

# Write height
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "metric_name": "height_cm",
    "metric_value": '"${HEIGHT}"',
    "unit": "cm"
  }'
```

### Step 3: Write Narratives to Data Ingestion Service
```bash
CLASSIFICATION=$(jq -r '.classification' /tmp/bmi_result.json)
ADVICE=$(jq -r '.advice' /tmp/bmi_result.json)

# Write classification
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "narrative_type": "bmi_classification",
    "narrative_text": "'"${CLASSIFICATION}"'"
  }'

# Write health advice
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "narrative_type": "health_advice",
    "narrative_text": "'"${ADVICE}"'"
  }'
```

## WHO BMI Classification Reference
- **Underweight:** BMI < 18.5
- **Normal weight:** 18.5 ≤ BMI < 25
- **Overweight:** 25 ≤ BMI < 30
- **Obese:** BMI ≥ 30

## Notes
- All calculations use metric units (kg, cm)
- Results are written to data-ingestion service for history tracking
- Classification follows WHO guidelines
- Health advice is evidence-based and includes standard medical disclaimer

#!/bin/bash
# Manual workflow tester for BMI Calculator Agent

set -e

echo "🧪 BMI Calculator Agent — Workflow Test"
echo "========================================"

# Load environment
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
  echo "✓ Loaded .env"
else
  echo "❌ .env file not found. Copy .env.example and configure."
  exit 1
fi

# Check required env vars
for var in DATA_INGESTION_BASE_URL DATA_INGESTION_ORG_ID DATA_INGESTION_AGENT_ID; do
  if [ -z "${!var}" ]; then
    echo "❌ $var not set in .env"
    exit 1
  fi
done

echo ""
echo "📊 Test Parameters:"
echo "  Weight: 70 kg"
echo "  Height: 175 cm"
echo ""

# Generate test run_id
export RUN_ID="test-$(date +%s)-$(uuidgen | cut -d'-' -f1)"
echo "🆔 Test run_id: $RUN_ID"
echo ""

# Set test inputs
export WEIGHT_KG=70
export HEIGHT_CM=175

echo "1️⃣ Executing BMI Calculation..."
python3 -c '
import sys, json, os

# Get inputs
weight_kg = float(os.getenv("WEIGHT_KG"))
height_cm = float(os.getenv("HEIGHT_CM"))
run_id = os.getenv("RUN_ID")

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
    advice = "Consider gradual weight management through portion control and increased physical activity."
else:
    classification = "Obese"
    advice = "We recommend consulting a healthcare professional for a comprehensive health assessment."

advice += " Note: BMI is one indicator among many. Consult a healthcare professional for personalized advice."

result = {
    "bmi_value": round(bmi, 1),
    "weight_kg": weight_kg,
    "height_cm": height_cm,
    "classification": classification,
    "advice": advice,
    "run_id": run_id
}

print(json.dumps(result, indent=2))
' | tee /tmp/bmi_test_result.json

echo ""
echo "2️⃣ Writing to Data Ingestion Service..."

BMI_VALUE=$(jq -r '.bmi_value' /tmp/bmi_test_result.json)
WEIGHT=$(jq -r '.weight_kg' /tmp/bmi_test_result.json)
HEIGHT=$(jq -r '.height_cm' /tmp/bmi_test_result.json)
CLASSIFICATION=$(jq -r '.classification' /tmp/bmi_test_result.json)
ADVICE=$(jq -r '.advice' /tmp/bmi_test_result.json)

# Write BMI metric
echo "  → Writing bmi_value metric..."
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/metrics" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "metric_name": "bmi_value",
    "metric_value": '"${BMI_VALUE}"',
    "unit": "kg/m²"
  }' | jq -c .

# Write classification narrative
echo "  → Writing classification narrative..."
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/results/narratives" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "run_id": "'"${RUN_ID}"'",
    "narrative_type": "bmi_classification",
    "narrative_text": "'"${CLASSIFICATION}"'"
  }' | jq -c .

echo ""
echo "3️⃣ Querying Test Results..."
curl -s -X POST "${DATA_INGESTION_BASE_URL}/data/query" \
  -H "Content-Type: application/json" \
  -d '{
    "organisation_id": "'"${DATA_INGESTION_ORG_ID}"'",
    "agent_id": "'"${DATA_INGESTION_AGENT_ID}"'",
    "table": "result_metrics",
    "filters": {"run_id": "'"${RUN_ID}"'"},
    "limit": 10
  }' | jq .

echo ""
echo "========================================"
echo "✅ Workflow test complete!"
echo ""
echo "Test run_id: $RUN_ID"
echo ""
echo "To clean up test data, run:"
echo "  curl -X DELETE ${DATA_INGESTION_BASE_URL}/data/results?run_id=${RUN_ID}"

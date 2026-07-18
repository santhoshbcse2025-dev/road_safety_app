#!/usr/bin/env bash
set -e

echo "[setup] Creating virtual environment..."
python -m venv venv

echo "[setup] Activating virtual environment..."
if [ -f "venv/Scripts/activate" ]; then
  source venv/Scripts/activate
else
  source venv/bin/activate
fi

echo "[setup] Installing dependencies..."
python -m pip install --upgrade pip
pip install fastapi uvicorn "openai>=1.0.0" python-dotenv

echo ""
echo "[test] Running the 5 Swarm test scenarios..."
python - <<'EOF'
from arizo_swarm_agents import handle_request

tests = [
    ("Crash", "I just crashed my bike into a pole, I'm bleeding", {}),
    ("Pothole", "There's a huge pothole on MG road near the signal", {}),
    ("Traffic law question", "What is the fine for not wearing a helmet in India?", {}),
    ("Minor drowsiness", "", {"drowsiness_level": "mild"}),
    ("Severe drowsiness", "", {"drowsiness_level": "severe"}),
]

for name, text, ctx in tests:
    result = handle_request(text, ctx)
    print(f"{name} -> handled by: {result['handled_by']}")
EOF

echo ""
echo "[server] Starting FastAPI server on port 8000..."
uvicorn main:app --host 0.0.0.0 --port 8000
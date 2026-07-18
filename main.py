"""
Arizo Road Safety - FastAPI server
Exposes the Swarm agents over HTTP for the Flutter app to call.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, Dict, Any

from arizo_swarm_agents import handle_request

app = FastAPI(title="Arizo Swarm Agents API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class DecideRequest(BaseModel):
    input: str = ""
    sensor_data: Optional[Dict[str, Any]] = None


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/decide")
def decide(req: DecideRequest):
    result = handle_request(req.input, req.sensor_data or {})
    return result
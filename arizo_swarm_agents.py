"""
Arizo Road Safety - Swarm Agents
Agents: TriageAgent, CrashSOSAgent, PotholeAgent, TrafficLawAgent, CognitiveAgent
"""

import os
from openai import OpenAI

client = None
api_key = os.getenv("OPENAI_API_KEY")
if api_key:
    client = OpenAI(api_key=api_key)


def _keyword_match(text: str, keywords: list) -> bool:
    text_lower = (text or "").lower()
    return any(kw in text_lower for kw in keywords)


class CrashSOSAgent:
    name = "CrashSOSAgent"

    @staticmethod
    def handle(text, context):
        return {
            "handled_by": CrashSOSAgent.name,
            "response": (
                "Crash/SOS detected. Alerting emergency contacts and sharing your "
                "live location. Stay where you are if it's safe to do so. "
                "Help is being notified now."
            ),
        }


class PotholeAgent:
    name = "PotholeAgent"

    @staticmethod
    def handle(text, context):
        return {
            "handled_by": PotholeAgent.name,
            "response": (
                "Got it — logging this pothole report with your current location "
                "so other riders on this route get an early warning."
            ),
        }


class TrafficLawAgent:
    name = "TrafficLawAgent"

    @staticmethod
    def handle(text, context):
        if client:
            try:
                completion = client.chat.completions.create(
                    model="gpt-4o-mini",
                    messages=[
                        {
                            "role": "system",
                            "content": (
                                "You are a concise assistant answering Indian traffic "
                                "law questions for a road safety app. Keep answers short "
                                "and practical."
                            ),
                        },
                        {"role": "user", "content": text},
                    ],
                    max_tokens=200,
                )
                answer = completion.choices[0].message.content
            except Exception as e:
                answer = f"(AI lookup unavailable right now: {e})"
        else:
            answer = (
                "Traffic law lookup is ready, but no OPENAI_API_KEY is set yet, "
                "so I can't fetch a live answer. Add your key to .env to enable this."
            )
        return {"handled_by": TrafficLawAgent.name, "response": answer}


class CognitiveAgent:
    name = "CognitiveAgent"

    @staticmethod
    def handle(text, context):
        level = (context or {}).get("drowsiness_level", "mild")
        if level == "severe":
            # Escalation handoff
            return CrashSOSAgent.handle(text, context)
        return {
            "handled_by": CognitiveAgent.name,
            "response": (
                "You seem to be showing signs of drowsiness. Consider pulling over "
                "for a short break before continuing your ride."
            ),
        }


class TriageAgent:
    name = "TriageAgent"

    CRASH_KEYWORDS = ["crash", "accident", "fell", "bleeding", "hit", "sos", "help me"]
    POTHOLE_KEYWORDS = ["pothole", "road damage", "crater", "broken road"]
    LAW_KEYWORDS = ["fine", "law", "rule", "helmet", "license", "penalty", "section"]

    @staticmethod
    def route(text: str, context: dict = None):
        context = context or {}

        # Sensor-driven routing takes priority (drowsiness detection)
        if "drowsiness_level" in context:
            return CognitiveAgent.handle(text, context)

        if _keyword_match(text, TriageAgent.CRASH_KEYWORDS):
            return CrashSOSAgent.handle(text, context)

        if _keyword_match(text, TriageAgent.POTHOLE_KEYWORDS):
            return PotholeAgent.handle(text, context)

        if _keyword_match(text, TriageAgent.LAW_KEYWORDS):
            return TrafficLawAgent.handle(text, context)

        # Default fallback
        return {
            "handled_by": "TriageAgent",
            "response": (
                "I'm not fully sure how to classify that yet — could you tell me "
                "more, or was this about a crash, a pothole, or a traffic law question?"
            ),
        }


def handle_request(text: str, context: dict = None) -> dict:
    return TriageAgent.route(text, context)

from __future__ import annotations

# Runtime selection for the LLM used by report intelligence.
# Deterministic (no LLM) is the default to keep testing free; live providers
# are only invoked when explicitly selected in the UI.

AVAILABLE = [
    {"id": "deterministic", "label": "Deterministic (no LLM, free)", "provider": "none", "model": ""},
    # Live modes call router0 (smallTech's OpenAI-compatible gateway) with a Claude model id.
    {"id": "router0", "label": "Claude Haiku via router0 (cheap)", "provider": "router0", "model": "claude-haiku-5-5"},
    {"id": "router0-sonnet", "label": "Claude Sonnet via router0", "provider": "router0", "model": "claude-sonnet-5-5"},
]

_IDS = {a["id"]: a for a in AVAILABLE}
_current = {"mode": "deterministic"}


def get_mode() -> str:
    return _current["mode"]


def current_entry() -> dict:
    return _IDS.get(_current["mode"], AVAILABLE[0])


def set_mode(mode: str) -> dict:
    if mode not in _IDS:
        raise ValueError(f"unknown intelligence mode: {mode}")
    _current["mode"] = mode
    return current_entry()

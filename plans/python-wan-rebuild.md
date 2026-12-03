---
name: Python WAN Rebuild
overview: Rebuild the WAN 2.2 Prompt Creator as a Python FastAPI app at wan-prompt-creator-2, preserving the live form + 3-step Ollama pipeline while dropping Spring Boot and dead Miniaturas leftovers.
todos:
  - id: scaffold
    content: "Create wan-prompt-creator-2 project: pyproject.toml, FastAPI app skeleton, config, Dockerfile"
    status: completed
  - id: port-pipeline
    content: Port CreatorService 3-stage prompts + Ollama httpx client with timeouts and shared client
    status: completed
  - id: port-api
    content: Implement POST /creator/generate with typed schema matching creator.js payload
    status: completed
  - id: port-ui
    content: Port index.html + creator.js + style.css and only required AdminLTE/Select2/Bootstrap assets
    status: completed
  - id: run-docs
    content: README + start scripts; verify local generate against Ollama matches Java behavior
    status: completed
source: C:\Users\bensh\Documents\Projects\wan-prompt-creator
target: C:\Users\bensh\Documents\Projects\wan-prompt-creator-2
---

# Python WAN Prompt Creator Rebuild

## Goal

Rebuild `wan-prompt-creator` at `wan-prompt-creator-2` in **Python + FastAPI**. Same product behavior; lighter runtime; better HTTP handling around Ollama.

## What to preserve (behavioral contract)

**Live product only** (drop Miniaturas login/check/display, chat UI, broken `/creator` route):

- Form fields: scene, lighting, style, protagonistAction (taggable), cameraAngle, cameraMovement, cameraDevice
- Option catalogs from `wan-prompt-creator/src/main/resources/static/common/creator.js` (including NSFW lists)
- `POST /creator/generate` JSON payload → plain-text final prompt
- Exact 3-stage prompt templates from `CreatorService.java`:
  1. Caption + character from scene + style
  2. Action paragraph from refined scene + protagonist actions
  3. Single image-to-video prompt (no extra explanation)
- Ollama via `POST {OLLAMA_ADDRESS}/api/chat`, env defaults:
  - `OLLAMA_ADDRESS=http://localhost:11434`
  - `OLLAMA_MODEL=reefer/monicacodestral22b:latest`
  - system: `"You are a helpful assistant."`, `stream: false` for parity (streaming can be a later enhancement)

**UI default:** Port the live AdminLTE page (`index.html` + `creator.js` + minimal Select2/Bootstrap/AdminLTE assets + `style.css`) so look and control behavior stay the same. Do not vendor the entire `bower_components` tree — only what the live page loads.

## Stack

| Layer | Choice |
|-------|--------|
| Runtime | Python 3.12+ |
| API / static | FastAPI + Uvicorn |
| HTTP to Ollama | `httpx` (shared async client, timeouts, connection reuse) |
| Config | pydantic-settings from env |
| Deps | `pyproject.toml` + `uv` or `pip` |
| Deploy | Dockerfile + simple `start` script (mirror current Ollama env wiring) |

## Target layout

```
wan-prompt-creator-2/
  plans/
  app/
    main.py              # FastAPI app, static mount, routes
    config.py            # OLLAMA_* settings
    schemas.py           # GenerateRequest model
    services/
      ollama.py          # chat client
      creator.py         # 3-stage pipeline (port prompts verbatim)
  static/                # trimmed AdminLTE + common/
  templates/ or static/index.html
  pyproject.toml
  README.md
  Dockerfile
```

## API surface

```
GET  /                 → serve prompt creator page
POST /creator/generate → GenerateRequest → str (final prompt or friendly error)
```

Omit `/chat`, `/login`, `/creator` unless explicitly re-added later.

Request model mirrors current JS:

```python
scene: str
lighting: list[str] = []
style: list[str] = []
protagonistAction: list[str] = []
cameraAngle: list[str] = []
cameraMovement: list[str] = []
cameraDevice: list[str] = []
isNsfw: bool = True  # accepted for parity; unused in prompt text
```

## Performance wins (vs Spring Boot)

1. Far smaller process / faster cold start than Spring Boot + Tomcat
2. Reused `httpx.AsyncClient` (pooling) instead of `new RestTemplate()` per call
3. Explicit connect/read timeouts on Ollama calls
4. Async request handling so the server stays responsive under concurrent generates
5. Trimmed static assets (no unused AdminLTE plugins)

Note: wall-clock for one generate is still dominated by **3 serial Ollama round-trips**. Framework change does not speed the model. Optional later enhancement: SSE/progress per stage so the UI feels faster without changing final output.

## Parity checklist (acceptance)

- Same form fields, option lists, Select2 multi-select + tags on actions
- Same JSON → same 3 prompt strings sent to Ollama (byte-for-byte template text)
- Unavailable Ollama → same class of user-facing error message
- Env vars override address/model
- Runs locally with `uvicorn` and via Docker with `host.docker.internal` for Ollama on Windows

## Out of scope (v1)

- Model/server picker UI (README noted as unfinished in original)
- Streaming / stage progress UI
- Auth, DB, Miniaturas remnants
- Wiring unused `cameraAdvanced` options

## Source references

| Piece | Path in original |
|-------|------------------|
| Prompt pipeline | `src/main/java/br/com/cmabreu/service/CreatorService.java` |
| Ollama client | `src/main/java/br/com/cmabreu/service/PromptService.java` |
| Generate endpoint | `src/main/java/br/com/cmabreu/controller/CreatorController.java` |
| Live UI | `src/main/resources/templates/index.html` |
| Option catalogs + AJAX | `src/main/resources/static/common/creator.js` |
| App CSS | `src/main/resources/static/common/style.css` |

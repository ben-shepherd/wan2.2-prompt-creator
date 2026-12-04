# WAN 2.2 Prompt Creator (Python)

Local FastAPI app that turns a scene brief plus lighting, style, and camera choices into a WAN 2.2 image-to-video prompt via a 3-stage Ollama pipeline.

## Credits

This project is a **Python rebuild** of Magno Mabreu’s Java Spring Boot app:

- **[icemagno/wan-prompt-creator](https://github.com/icemagno/wan-prompt-creator)** — previous creator (Java / Spring Boot)

That project itself builds on:

- **[NUVoize/wan22-brkn-prompt-helper](https://github.com/NUVoize/wan22-brkn-prompt-helper)** — WAN 2.2 · BRKN AI Prompt Generator

### What changed in this rebuild

| Kept from the Java app | Changed here |
|------------------------|--------------|
| Form fields and option catalogs | Stack: Spring Boot / Java → FastAPI / Python 3.12+ |
| 3-stage Ollama prompt pipeline | Dropped Miniaturas login, chat UI, and unused routes |
| `POST /creator/generate` contract | Dark “editing bay” UI (AdminLTE shell removed) |
| Local Ollama + Docker wiring | Prompt history; remembers recent typed protagonist actions |
| | Trimmed static assets; `bin/` launchers (Windows + bash) |
| | GitHub Pages promo site + guide under `docs/` |

## Website & guide

Promotional page and short docs live in [`docs/`](docs/) for [GitHub Pages](https://docs.github.com/en/pages):

1. Push this repo to GitHub
2. **Settings → Pages → Build and deployment**
3. Source: **Deploy from a branch** → branch `main` (or your default) → folder `/docs`
4. Site URL will be `https://<user>.github.io/<repo>/`

Local preview:

```bat
bin\preview-pages.bat
```

```bash
./bin/preview-pages.sh
```

Then open http://localhost:8765/

## Requirements

- Python 3.12+
- Local [Ollama](https://ollama.com/) with a chat model pulled

## Quick start (local)

Windows:

```bat
bin\start.bat
```

macOS / Linux:

```bash
./bin/start.sh
```

Stop or restart:

```bat
bin\stop.bat
bin\restart.bat
```

```bash
./bin/stop.sh
./bin/restart.sh
```

Or manually:

```bat
python -m venv .venv
.venv\Scripts\pip install -e .
.venv\Scripts\python -m uvicorn app.main:app --host 0.0.0.0 --port 8080
```

Open http://localhost:8080

## Environment

| Variable | Default |
|----------|---------|
| `OLLAMA_ADDRESS` | `http://localhost:11434` |
| `OLLAMA_MODEL` | `reefer/monicacodestral22b:latest` |

Docker defaults `OLLAMA_ADDRESS` to `http://host.docker.internal:11434` so the container can reach Ollama on Windows/macOS.

## API

- `GET /` — prompt creator UI
- `POST /creator/generate` — JSON body → plain-text final prompt

Payload fields: `scene`, `lighting[]`, `style[]`, `protagonistAction[]`, `cameraAngle[]`, `cameraMovement[]`, `cameraDevice[]`

## Docker

```bat
start-docker.bat
```

Or:

```bat
docker build -t wan-prompt-creator:0.1 .
docker run --name wan-prompt -p 8080:8080 ^
  -e OLLAMA_ADDRESS=http://host.docker.internal:11434 ^
  -e OLLAMA_MODEL=reefer/monicacodestral22b:latest ^
  wan-prompt-creator:0.1
```

## Other models you can try

```
reefer/monicacodestral22b:latest
HammerAI/mythomax-l2:latest
qwen2.5:latest
llama3.1:latest
```

# WAN 2.2 Prompt Creator (Python)

FastAPI rebuild of the Java WAN 2.2 Prompt Creator. Same form + 3-stage Ollama pipeline; no Miniaturas/chat leftovers.

Based on [WAN 2.2 - BRKN AI Prompt Generator](https://github.com/NUVoize/wan22-brkn-prompt-helper).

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

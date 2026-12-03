# Implementation todos (tomorrow)

Track progress here when building. Source plan: [python-wan-rebuild.md](./python-wan-rebuild.md).

- [x] **scaffold** — Create project: `pyproject.toml`, FastAPI app skeleton, `config.py`, Dockerfile
- [x] **port-pipeline** — Port `CreatorService` 3-stage prompts + Ollama `httpx` client (timeouts, shared client)
- [x] **port-api** — `POST /creator/generate` with typed schema matching `creator.js` payload
- [x] **port-ui** — Port `index.html` + `creator.js` + `style.css` and only required AdminLTE/Select2/Bootstrap assets
- [x] **run-docs** — README + start scripts; verify local generate against Ollama matches Java behavior

## Prompt templates to port verbatim

Copy from `wan-prompt-creator/.../CreatorService.java` — do not rewrite wording.

1. Caption + character (scene + style → one paragraph)
2. Action description (refined scene + protagonistAction → one paragraph)
3. Final image-to-video prompt (action + camera + lighting + device → single prompt only)

## Env defaults

```
OLLAMA_ADDRESS=http://localhost:11434
OLLAMA_MODEL=reefer/monicacodestral22b:latest
```

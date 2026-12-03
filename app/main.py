from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.responses import FileResponse, PlainTextResponse
from fastapi.staticfiles import StaticFiles

from app.config import settings
from app.schemas import GenerateRequest
from app.services import creator
from app.services.ollama import ollama_client

ROOT = Path(__file__).resolve().parent.parent
STATIC_DIR = ROOT / "static"
INDEX_HTML = STATIC_DIR / "index.html"


@asynccontextmanager
async def lifespan(_app: FastAPI):
    await ollama_client.start()
    try:
        yield
    finally:
        await ollama_client.stop()


app = FastAPI(title="WAN 2.2 Prompt Creator", version="0.1.0", lifespan=lifespan)

app.mount("/adminlte", StaticFiles(directory=STATIC_DIR / "adminlte"), name="adminlte")
app.mount("/common", StaticFiles(directory=STATIC_DIR / "common"), name="common")


@app.get("/")
async def index() -> FileResponse:
    return FileResponse(INDEX_HTML)


@app.post("/creator/generate", response_class=PlainTextResponse)
async def generate_prompt(payload: GenerateRequest) -> str:
    return await creator.generate(payload)


def run() -> None:
    import uvicorn

    uvicorn.run(
        "app.main:app",
        host=settings.host,
        port=settings.port,
        reload=False,
    )


if __name__ == "__main__":
    run()

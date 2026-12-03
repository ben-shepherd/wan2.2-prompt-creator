import httpx

from app.config import settings

UNAVAILABLE_MESSAGE = (
    "The local Ollama service is currently unavailable. Please ensure it is running."
)
GENERIC_ERROR_MESSAGE = "An error occurred while communicating with the Ollama service."


class OllamaClient:
    def __init__(self) -> None:
        self._client: httpx.AsyncClient | None = None

    async def start(self) -> None:
        timeout = httpx.Timeout(
            connect=settings.ollama_connect_timeout,
            read=settings.ollama_read_timeout,
            write=30.0,
            pool=5.0,
        )
        self._client = httpx.AsyncClient(timeout=timeout)

    async def stop(self) -> None:
        if self._client is not None:
            await self._client.aclose()
            self._client = None

    async def send_prompt(self, prompt: str) -> str:
        if self._client is None:
            raise RuntimeError("OllamaClient is not started")

        payload = {
            "model": settings.ollama_model,
            "stream": False,
            "messages": [
                {"role": "system", "content": "You are a helpful assistant."},
                {"role": "user", "content": prompt},
            ],
        }

        url = f"{settings.ollama_address.rstrip('/')}/api/chat"
        try:
            response = await self._client.post(url, json=payload)
            response.raise_for_status()
            data = response.json()
            return data["message"]["content"]
        except httpx.ConnectError:
            print(f"Error connecting to the Ollama service at {url}")
            return UNAVAILABLE_MESSAGE
        except httpx.TimeoutException as exc:
            print(f"Timeout talking to Ollama: {exc}")
            return UNAVAILABLE_MESSAGE
        except Exception as exc:
            print(f"An error occurred while processing the Ollama response: {exc}")
            return GENERIC_ERROR_MESSAGE


ollama_client = OllamaClient()

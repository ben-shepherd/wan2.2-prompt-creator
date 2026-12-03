FROM python:3.12-slim

WORKDIR /app

COPY pyproject.toml README.md ./
COPY app ./app
COPY static ./static

RUN pip install --no-cache-dir .

EXPOSE 8080

ENV OLLAMA_ADDRESS=http://host.docker.internal:11434
ENV OLLAMA_MODEL=reefer/monicacodestral22b:latest

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]

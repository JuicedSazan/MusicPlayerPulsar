FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Cloady routes traffic to the container's public port (3000); Render keeps using
# its own $PORT through render.yaml.
ENV PORT=3000
EXPOSE 3000

CMD ["gunicorn", "server:app", "--workers", "1", "--threads", "8", "--timeout", "180", "--bind", "0.0.0.0:3000"]

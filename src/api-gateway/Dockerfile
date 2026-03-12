# ---- Build Stage ----
FROM python:3.11-slim AS builder

WORKDIR /app

COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# ---- Final Stage ----
FROM python:3.11-slim

WORKDIR /app

COPY --from=builder /root/.local /home/appuser/.local

# Remove any unnecessary entrypoint scripts
RUN rm -rf docker-entrypoint.d/*

COPY app.py .

ENV PATH=/home/appuser/.local/bin:$PATH

RUN useradd -m appuser
USER appuser

EXPOSE 8000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
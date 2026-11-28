FROM python:3.11-slim

WORKDIR /app

# Install minimal OS deps for common Python wheels (Pillow, etc.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libjpeg62-turbo \
    zlib1g \
    libpng16-16 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade pip && \
    python -m pip install --no-cache-dir -r requirements.txt

COPY . .

# Keep the model in Hugging Face rather than Git, and include it in the
# container image so the service does not download it on every restart.
ARG MODEL_URL=https://huggingface.co/ahmaddizo/crophix-plant-disease-model/resolve/main/plant_disease_model.keras
ENV MODEL_URL=${MODEL_URL}
RUN python download_model.py

ENV PORT=5000 \
    KERAS_BACKEND=tensorflow \
    TF_NUM_INTRAOP_THREADS=1 \
    TF_NUM_INTEROP_THREADS=1
EXPOSE 5000

CMD ["sh", "-c", "exec gunicorn --bind 0.0.0.0:${PORT:-5000} --workers 1 --threads 1 --timeout 900 --access-logfile - --error-logfile - wsgi:app"]

FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends libglib2.0-0 && rm -rf /var/lib/apt/lists/*
RUN useradd -m -u 1000 user
USER user
ENV PATH=/home/user/.local/bin:$PATH \
    HF_HOME=/home/user/.cache/huggingface \
    DEEPSHIELD_DB=/home/user/data/deepshield.db \
    DEEPSHIELD_HOSTS="*" \
    DEEPSHIELD_ORIGINS="https://deepshield-ashy.vercel.app"
WORKDIR /app
COPY --chown=user requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=user . .
RUN mkdir -p /home/user/data
# Download the models at build time so the first request is not a multi-GB download
RUN python -c "from backend import detector; from huggingface_hub import snapshot_download; [snapshot_download(i) for i, _ in detector.SPECS]"
EXPOSE 7860
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "7860"]

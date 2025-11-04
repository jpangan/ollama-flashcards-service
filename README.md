# Ollama Flashcards Service

Ollama server for generating flashcards from documents. Deployed on Google Cloud Run.

## ⚠️ First Time Setup

**Before deploying, please read:** [SETUP.md](./SETUP.md)

This guide will help you install:
- Google Cloud SDK
- Docker Desktop
- Set up your Google Cloud project

## Setup

### Prerequisites

1. ✅ Google Cloud SDK installed ([install guide](SETUP.md#1-install-google-cloud-sdk))
2. ✅ Docker Desktop installed and running ([install guide](SETUP.md#2-install-docker-desktop))
3. ✅ Google Cloud project created ([setup guide](SETUP.md#3-createselect-google-cloud-project))

### Quick Deploy

1. **Get your project ID:**
```bash
gcloud projects list
```

2. **Use the improved deployment script (recommended):**
```bash
chmod +x quick-deploy.sh
./quick-deploy.sh YOUR_ACTUAL_PROJECT_ID us-central1
```

Or use the original script:
```bash
chmod +x deploy.sh
./deploy.sh YOUR_ACTUAL_PROJECT_ID us-central1
```

**Important:** Replace `YOUR_ACTUAL_PROJECT_ID` with your real Google Cloud project ID (lowercase, no special characters except hyphens).

3. Get your service URL:
```bash
gcloud run services describe ollama-flashcards-service \
  --region us-central1 \
  --format 'value(status.url)'
```

3. Test the service:
```bash
curl https://YOUR_SERVICE_URL/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3.2",
    "prompt": "Hello, how are you?",
    "stream": false
  }'
```

## Configuration

### Environment Variables

- `OLLAMA_HOST`: Set to `0.0.0.0` to accept external connections (configured in deploy.sh)

### Available Models

The service comes with `llama3.2` pre-installed. To add more models:

1. SSH into the container:
```bash
gcloud run services exec ollama-flashcards-service -- /bin/bash
```

2. Pull additional models:
```bash
ollama pull mistral
ollama pull llama3
```

## Cost Optimization

- **min-instances**: Set to 0 to scale to zero (saves money)
- **max-instances**: Limit to prevent runaway costs
- **memory**: 4Gi is sufficient for llama3.2, increase for larger models

## Monitoring

View logs:
```bash
gcloud run services logs read ollama-flashcards-service --region us-central1
```

## Troubleshooting

### Cold Start Issues

If experiencing long cold starts, set `--min-instances 1` in deploy.sh (costs more but faster).

### Model Not Found

If model isn't pulled during startup, SSH into container and pull manually:
```bash
gcloud run services exec ollama-flashcards-service -- ollama pull llama3.2
```


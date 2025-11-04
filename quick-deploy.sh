#!/bin/bash

# Quick deployment script with better error checking
# Usage: ./quick-deploy.sh [PROJECT_ID] [REGION]

set -e  # Exit on error

PROJECT_ID=${1}
REGION=${2:-"us-central1"}
SERVICE_NAME="ollama-flashcards-service"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🚀 Ollama Service Deployment Script"
echo "===================================="

# Check if PROJECT_ID is provided
if [ -z "$PROJECT_ID" ] || [ "$PROJECT_ID" = "YOUR_PROJECT_ID" ]; then
    echo -e "${RED}❌ Error: Project ID is required${NC}"
    echo "Usage: ./quick-deploy.sh YOUR_PROJECT_ID [REGION]"
    echo ""
    echo "Get your project ID with: gcloud projects list"
    exit 1
fi

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo -e "${RED}❌ Error: gcloud CLI not found${NC}"
    echo "Install it with: brew install --cask google-cloud-sdk"
    echo "Or visit: https://cloud.google.com/sdk/docs/install"
    exit 1
fi

# Check if Docker is installed and running
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Error: Docker not found${NC}"
    echo "Install Docker Desktop from: https://www.docker.com/products/docker-desktop"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo -e "${RED}❌ Error: Docker daemon is not running${NC}"
    echo "Please start Docker Desktop and wait for it to fully start"
    exit 1
fi

echo -e "${GREEN}✓${NC} Prerequisites check passed"
echo ""

# Set project
echo "📋 Setting project to: $PROJECT_ID"
gcloud config set project $PROJECT_ID

# Enable required APIs
echo "🔧 Enabling required APIs..."
gcloud services enable run.googleapis.com --quiet
gcloud services enable containerregistry.googleapis.com --quiet
gcloud services enable cloudbuild.googleapis.com --quiet

# Configure Docker auth
echo "🔐 Configuring Docker authentication..."
gcloud auth configure-docker --quiet

# Build Docker image for amd64/linux (required by Cloud Run)
echo "📦 Building Docker image for amd64/linux platform..."
IMAGE_NAME="gcr.io/$PROJECT_ID/$SERVICE_NAME:latest"
docker build --platform linux/amd64 -f Dockerfile.with-models -t $IMAGE_NAME .

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Docker build failed${NC}"
    exit 1
fi

# Push image
echo "📤 Pushing image to Google Container Registry..."
docker push $IMAGE_NAME

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Docker push failed${NC}"
    exit 1
fi

# Deploy to Cloud Run
echo "☁️  Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
  --image $IMAGE_NAME \
  --platform managed \
  --region $REGION \
  --allow-unauthenticated \
  --port 11434 \
  --memory 4Gi \
  --cpu 2 \
  --timeout 3600 \
  --min-instances 0 \
  --max-instances 10 \
  --set-env-vars OLLAMA_HOST=0.0.0.0 \
  --quiet

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Cloud Run deployment failed${NC}"
    exit 1
fi

# Get service URL
echo ""
echo -e "${GREEN}✅ Deployment complete!${NC}"
echo ""
echo "📝 Service URL:"
SERVICE_URL=$(gcloud run services describe $SERVICE_NAME --region $REGION --format 'value(status.url)')
echo -e "${GREEN}$SERVICE_URL${NC}"
echo ""
echo "🔧 Add this to your Vercel environment variables:"
echo "   OLLAMA_URL=$SERVICE_URL"
echo ""
echo "🧪 Test the service:"
echo "   curl $SERVICE_URL/api/generate -H 'Content-Type: application/json' -d '{\"model\":\"llama3.2\",\"prompt\":\"Hello\",\"stream\":false}'"


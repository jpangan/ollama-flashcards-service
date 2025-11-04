# Setup Guide for Ollama Service Deployment

This guide will help you set up the required tools before deploying to Google Cloud Run.

## Prerequisites Installation

### 1. Install Google Cloud SDK

**On macOS:**
```bash
# Using Homebrew (recommended)
brew install --cask google-cloud-sdk

# Or download from: https://cloud.google.com/sdk/docs/install
```

**After installation:**
```bash
# Initialize gcloud
gcloud init

# Authenticate
gcloud auth login

# Set up Docker authentication
gcloud auth configure-docker
```

### 2. Install Docker Desktop

**On macOS:**
```bash
# Using Homebrew
brew install --cask docker

# Or download from: https://www.docker.com/products/docker-desktop
```

**After installation:**
1. Open Docker Desktop application
2. Wait for it to start (Docker icon in menu bar should be steady)
3. Verify it's running:
```bash
docker --version
docker ps
```

### 3. Create/Select Google Cloud Project

```bash
# List existing projects
gcloud projects list

# Create a new project (if needed)
gcloud projects create YOUR_PROJECT_ID --name="Flashcards Ollama Service"

# Set the project
gcloud config set project YOUR_PROJECT_ID

# Enable billing (required for Cloud Run)
# Do this in the Google Cloud Console: https://console.cloud.google.com/billing
```

### 4. Enable Required APIs

```bash
gcloud services enable run.googleapis.com
gcloud services enable containerregistry.googleapis.com
gcloud services enable cloudbuild.googleapis.com
```

## Optional: Install Ollama Locally (for testing)

You don't need Ollama locally to deploy to Cloud Run, but it's useful for testing:

```bash
# Install Ollama
curl -fsSL https://ollama.com/install.sh | sh

# Test it
ollama serve &
ollama pull llama3.2
```

## Deploying to Cloud Run

Once all prerequisites are installed:

1. **Update deploy.sh with your actual project ID:**
   ```bash
   # Edit deploy.sh and replace YOUR_PROJECT_ID with your actual project ID
   # Or pass it as an argument:
   ./deploy.sh your-actual-project-id us-central1
   ```

2. **Make sure Docker Desktop is running**

3. **Run the deployment:**
   ```bash
   ./deploy.sh your-actual-project-id us-central1
   ```

## Troubleshooting

### Docker daemon not running
- Open Docker Desktop application
- Wait for it to fully start (check menu bar icon)
- Try `docker ps` to verify

### gcloud not found
- Make sure Google Cloud SDK is installed
- Restart your terminal
- Verify installation: `which gcloud`

### Permission errors
- Run `gcloud auth login`
- Run `gcloud auth configure-docker`

### Project ID issues
- Use lowercase project IDs only
- No special characters except hyphens
- Get your project ID from: `gcloud projects list`


#!/bin/bash

# Start Ollama server
ollama serve &

# Wait for server to be ready
sleep 5

# Pull the model (llama3.2 is lightweight and fast)
echo "Pulling llama3.2 model..."
ollama pull llama3.2

# Keep the container running
wait


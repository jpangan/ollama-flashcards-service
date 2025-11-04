FROM ollama/ollama:latest

# Set working directory
WORKDIR /app

# Expose Ollama port
EXPOSE 11434

# Start Ollama server
CMD ["ollama", "serve"]


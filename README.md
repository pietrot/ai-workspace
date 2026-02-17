# AI Workspace Setup

This repository provides a pre-configured local development environment for AI applications. It uses Docker to spin up a suite of essential services, allowing you to quickly start building and experimenting with various AI models and tools.

## Features

- **Unified AI Gateway**: [LiteLLM Proxy](https://docs.litellm.ai/) to interact with multiple AI providers (OpenAI, Gemini, Anthropic, etc.) and local models through a single API.
- **Local Language Models**: [Ollama](https://ollama.com/) integration for running powerful open-source models like Llama 3, Qwen, and Mistral directly on your machine.
- **Persistent Storage**: [PostgreSQL](https://www.postgresql.org/) database for storing application data.
- **In-Memory Caching**: [Redis](https://redis.io/) for caching, rate limiting, and message queuing.
- **Cloud Storage Emulation**: A local [Google Cloud Storage (GCS) emulator](https://github.com/fsouza/fake-gcs-server) for file storage, eliminating the need for a real cloud account during development.
- **Simple Command Interface**: A `Justfile` provides simple commands for managing the entire environment.

## Prerequisites

Before you begin, ensure you have the following installed:

- [Docker](https://www.docker.com/get-started) & Docker Compose
- [Just](https://github.com/casey/just) (a command runner)

  ```bash
  # On macOS with Homebrew
  brew install just
  ```

- [direnv](https://formulae.brew.sh/formula/direnv#default) (environment switcher)

  ```bash
  # On macOS with Homebrew
  brew install direnv
  ```

## Quick Start

1. **Clone the repository:**

   ```bash
   git clone https://github.com/pietrot/ai-workspace.git
   cd ai-workspace
   ```

2. **Configure API Keys:**

   - Copy the example environment file: `cp .env.example .env`
   - Edit the `.env` file to add your API keys for services like OpenAI, Gemini, or Anthropic. These keys will be used by LiteLLM.

3. **Run the setup command:**

   ```bash
   just setup
   ```

   This command will:

   - Start all the Docker containers.
   - Display the status of all services.

That's it! Your AI development environment is ready.

## Services Overview

The following services are started by `just up` and are accessible on `localhost`:

| Service       | URL                        | Description                                                  |
| ------------- | -------------------------- | ------------------------------------------------------------ |
| LiteLLM Proxy | `http://localhost:4000`    | Unified API for AI models. Use `sk-secureme` as the API key. |
| LiteLLM UI    | `http://localhost:4000/ui` | Web interface for LiteLLM to view logs and test models.      |
| Ollama        | `http://localhost:11434`   | API endpoint for running local models.                       |
| PostgreSQL    | `localhost:5432`           | Database server. (User: `admin`, Pass: `secureme`)           |
| Redis         | `localhost:6379`           | In-memory cache. (Pass: `secureme`)                          |
| GCS Emulator  | `http://localhost:4443`    | Local GCS-compatible object storage.                         |

## Common Commands

All commands are run from the root of the repository using `just`. Run `just --list` to see all available commands.

- `just setup`: Initializes the entire workspace.
- `just up`: Starts all Docker containers.
- `just down`: Stops all Docker containers.
- `just restart`: Restarts all containers.
- `just destroy`: Stops and removes all containers, networks, and volumes.
- `just logs`: Tails the logs from all running services.
- `just logs-litellm`: Tails the logs specifically for the LiteLLM service.
- `just health`: Checks the health status of all running services.

### Working with Ollama

- `just ollama-list`: List the models installed on your Ollama instance.
- `just ollama-pull`: Pulls some default models.

### Database and Redis

- `just psql`: Connect to the PostgreSQL database using `psql`.
- `just redis-cli`: Connect to the Redis instance.
- `just db-reset`: A destructive command that completely resets your PostgreSQL database.

## Configuration

### LiteLLM Models

By default, this setup is biased towards Gemini and Claude—they're the models we find ourselves reaching for most. But here's the thing: you're not locked into that choice. The whole point of LiteLLM is that it lets you use any model you want, whether that's OpenAI, Anthropic, Cohere, or completely free local models running on your own hardware.

Want to use a different model? Here's what you do:

1. **Edit the model configuration:**
   Open `local/litellm-config.yaml` and add your model to the `model_list`. The Ollama models are already there—just uncomment them if you want to use local models instead.

2. **Pull the model (if using Ollama):**

   ```bash
   docker exec ollama ollama pull llama2
   ```

   Use whatever model you want.

3. **Add your API keys (if needed):**
   Update your `.env` file with any API keys your new model requires. LiteLLM reads these environment variables automatically.

4. **Restart LiteLLM:**

   ```bash
   just litellm-restart
   ```

That's it. You've now got a completely custom AI setup that works exactly how you want it.

### Environment Variables

API keys and other secrets are managed in the `.env` file at the root of the project. This file is ignored by Git.

## Troubleshooting

- **Services won't start:**

  1. First, make sure Docker is running on your machine. You can verify this with `docker ps`.
  2. Check the logs for a specific container to find the error (e.g., `just logs-db` for PostgreSQL).

- **LiteLLM errors:**

  - This is often due to missing or incorrect API keys in your `.env` file. Double-check them.
  - It can also happen if the PostgreSQL database isn't ready when LiteLLM starts. A simple `just restart` usually fixes this.

- **Database connection problems:**
  - Make sure the PostgreSQL container is healthy with `docker ps | grep postgres`.
  - You can test the connection directly with `psql postgresql://admin:secureme@localhost:5432/main_db -c "SELECT 1"`.

## Project Structure

```
.
├── .env.example        # Example environment variables
├── Justfile              # Command runner recipes
├── README.md             # This file
├── docs/                 # Detailed documentation
└── local/                # Docker-related files
    ├── data/             # Persistent data for services (ignored by Git)
    ├── docker-compose.yml # Docker service definitions
    ├── init/             # Initialization scripts
    └── litellm-config.yaml # Configuration for LiteLLM
```

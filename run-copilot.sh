#!/bin/bash

VOLUME_PATH=~/copilot-workspace
FORCE_REBUILD=false
ENV_FILE=".env"

# 2. Pętla przetwarzająca wszystkie przekazane argumenty
while [[ $# -gt 0 ]]; do
  case "$1" in
    -v|--volume)
      VOLUME_PATH="$2"
      shift 2
      ;;
    -r|--rebuild)
      FORCE_REBUILD=true
      shift
      ;;
    -e|--env-file)
      ENV_FILE="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: $0 [options]"
      echo "Options:"
      echo "  -v, --volume       Set the volume path"
      echo "  -r, --rebuild      Force rebuild of the Docker image"
      echo "  -e, --env-file     Specify the environment file"
      echo "  -h, --help         Show this help message"
      exit 0
      ;;
    *)
      echo "Nieznana opcja: $1"
      exit 1
      ;;
  esac
done


# Check if the Docker image exists, if not, build it
is_agent=$(docker images | grep docker-agent)
if [ -z "$is_agent" ] || [ "$FORCE_REBUILD" = true ]; then
    echo "Building Docker image..."
    docker compose build
fi

if [ ! -d "$VOLUME_PATH" ]; then
    mkdir -p "$VOLUME_PATH"
fi

echo "Starting Copilot container..."
docker compose --env-file "$ENV_FILE" \
                   run \
                   --rm \
                   --quiet \
                   --volume "$VOLUME_PATH":/agent/workspace \
                   --workdir /agent/workspace \
                   docker-agent
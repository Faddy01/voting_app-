#!/bin/bash
# Removes only what belongs to the Voting App. It does not prune other
# Docker images, containers or volumes on this machine.
set -u

NAMESPACE="vote-app"
DOCKER_USER="${DOCKER_USER:-fawad9}"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

CONTEXT="$(kubectl config current-context 2>/dev/null || echo none)"
read -r -p "Delete namespace '$NAMESPACE' on cluster context '$CONTEXT'? [y/N] " answer
if [ "$answer" = "y" ]; then
    kubectl delete namespace "$NAMESPACE" --ignore-not-found
else
    echo "Kubernetes left unchanged."
fi

# Containers, network and anonymous volumes of this compose project only
docker compose -f "$REPO_DIR/docker-compose.yml" down --volumes

for img in vote result worker; do
    docker rmi "$DOCKER_USER/$img:latest" 2>/dev/null || echo "Image $DOCKER_USER/$img:latest was not removed (not found or in use)."
done

echo "Cleanup finished."

#!/bin/bash
# Docker-in-Docker helper script - Quick access to inner container

set -e

OUTER_CONTAINER="ubuntu22-dind"
INNER_CONTAINER="ros2-gazebo-inner"

# Check if outer container is running
if ! docker ps --format '{{.Names}}' | grep -q "^${OUTER_CONTAINER}$"; then
    echo "❌ Outer container '${OUTER_CONTAINER}' is not running."
    echo ""
    echo "Start it with:"
    echo "  ./start-both.sh"
    echo "  or"
    echo "  docker compose up -d"
    exit 1
fi

# Check if inner container is running
if ! docker exec ${OUTER_CONTAINER} docker ps --format '{{.Names}}' | grep -q "^${INNER_CONTAINER}$"; then
    echo "❌ Inner container '${INNER_CONTAINER}' is not running inside outer container."
    echo ""
    echo "Start it with:"
    echo "  docker exec ${OUTER_CONTAINER} docker run -d --name ${INNER_CONTAINER} --hostname ros2-gazebo -v /workspace/shared:/workspace/shared ros2-gazebo:latest tail -f /dev/null"
    exit 1
fi

# If command provided, execute it in the inner container
if [ $# -gt 0 ]; then
    echo "🚀 Executing in inner container: $*"
    echo ""
    docker exec ${OUTER_CONTAINER} docker exec ${INNER_CONTAINER} bash -c "source /opt/ros/jazzy/setup.bash && $*"
else
    # No command provided, open interactive shell
    echo "🚀 Accessing inner container (Ubuntu 24.04 + ROS2 Jazzy + Gazebo Harmonic)..."
    echo ""
    docker exec -it ${OUTER_CONTAINER} docker exec -it ${INNER_CONTAINER} bash
fi

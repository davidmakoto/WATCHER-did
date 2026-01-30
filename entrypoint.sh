#!/bin/bash
set -e

# Start Docker daemon
dockerd &

# Wait for Docker to start
echo "Waiting for Docker daemon to start..."
while ! docker info > /dev/null 2>&1; do
    sleep 1
done

echo "Docker daemon started successfully!"

# Build the inner container if it doesn't exist
if [[ "$(docker images -q ros2-gazebo:latest 2> /dev/null)" == "" ]]; then
    echo "Building inner container (Ubuntu 24.04 with ROS2 and Gazebo Harmonic)..."
    docker build -t ros2-gazebo:latest -f /workspace/Dockerfile.inner /workspace/
    echo "Inner container built successfully!"
else
    echo "Inner container already exists."
fi

# Auto-start inner container if requested
if [ "${AUTO_START_INNER}" = "true" ]; then
    CONTAINER_NAME="${INNER_CONTAINER_NAME:-ros2-gazebo-inner}"
    echo "Auto-starting inner container: ${CONTAINER_NAME}"
    
    # Remove old container if it exists
    docker rm -f ${CONTAINER_NAME} 2>/dev/null || true
    
    # Start the inner container in detached mode
    docker run -d \
        --name ${CONTAINER_NAME} \
        --hostname ros2-gazebo \
        -v /workspace/shared:/workspace/shared \
        ros2-gazebo:latest \
        tail -f /dev/null
    
    echo "Inner container '${CONTAINER_NAME}' is now running!"
    echo ""
    echo "To access it, run:"
    echo "  docker exec -it ${CONTAINER_NAME} bash"
    echo ""
fi

# Execute the command passed to the container
exec "$@"

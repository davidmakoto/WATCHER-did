#!/bin/bash
# Helper script to start both containers using Docker-in-Docker approach

set -e

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Starting Docker-in-Docker Setup                               ║"
echo "║  Outer: Ubuntu 22.04 with Docker                              ║"
echo "║  Inner: Ubuntu 24.04 with ROS2 Jazzy + Gazebo Harmonic       ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Start the outer container
echo "📦 Starting outer container (Ubuntu 22.04)..."
docker compose up -d

# Wait for the setup to complete
echo "⏳ Waiting for Docker daemon to initialize..."
sleep 3

# Monitor the build process
echo "🔨 Building inner container (this may take a few minutes)..."
docker logs -f ubuntu22-dind &
LOG_PID=$!

# Wait for the inner container to be ready
until docker exec ubuntu22-dind docker ps > /dev/null 2>&1; do
    sleep 2
done

# Give it a moment to complete the inner container startup
sleep 2
kill $LOG_PID 2>/dev/null || true

echo ""
echo "✅ Setup complete!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Container Status:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
docker exec ubuntu22-dind docker ps
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 Quick Access Commands:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🎯 EASIEST - Use the helper script:"
echo "  ./did.sh                                  # Interactive shell"
echo "  ./did.sh \"ros2 topic list\"               # Run commands"
echo "  ./did.sh \"gz sim --version\"              # Check Gazebo"
echo ""
echo "📦 Access outer container (Ubuntu 22.04):"
echo "  docker exec -it ubuntu22-dind bash"
echo ""
echo "🔧 Manual access to inner container:"
echo "  docker exec -it ubuntu22-dind docker exec -it ros2-gazebo-inner bash"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

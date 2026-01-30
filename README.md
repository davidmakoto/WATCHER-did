# Docker-in-Docker Setup with ROS2 and Gazebo Harmonic

This project creates a Docker-in-Docker environment where Ubuntu 24.04 (with ROS2 + Gazebo) runs inside an Ubuntu 22.04 container.

## Architecture

```
┌─────────────────────────────────────────────┐
│  Host System                                │
│  ┌───────────────────────────────────────┐  │
│  │ Outer Container (Ubuntu 22.04)        │  │
│  │ - Docker daemon running               │  │
│  │  ┌─────────────────────────────────┐  │  │
│  │  │ Inner Container (Ubuntu 24.04) │  │  │
│  │  │ - ROS2 Jazzy                   │  │  │
│  │  │ - Gazebo Harmonic              │  │  │
│  │  │ - ros-gz bridge                │  │  │
│  │  └─────────────────────────────────┘  │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

exi
## Prerequisites

- Docker installed on your host system
- Docker Compose installed

## Quick Start

```bash
./start-both.sh
```

This will:
1. Start the outer container (Ubuntu 22.04)
2. Build and auto-start the inner container (Ubuntu 24.04 + ROS2 + Gazebo)
3. Display access commands

**Access the containers:**

```bash
# 🚀 EASIEST: Use the helper script for interactive shell
./did.sh

# Or run commands directly in the inner container
./did.sh "ros2 topic list && echo '---' && gz sim --version"
./did.sh "ros2 run demo_nodes_cpp talker"

# Manual access (two-step):
# Step 1: Access outer container (Ubuntu 22.04)
docker exec -it ubuntu22-dind bash

# Step 2: From inside outer container, access inner container (Ubuntu 24.04 + ROS2 + Gazebo)
docker exec -it ros2-gazebo-inner bash

# Or use one-liner from host:
docker exec -it ubuntu22-dind docker exec -it ros2-gazebo-inner bash
```

**Test ROS2 and Gazebo:**

```bash
# Using the helper script (easiest)
./did.sh "ros2 topic list && gz sim --version"

# Or manually
docker exec ubuntu22-dind docker exec ros2-gazebo-inner bash -c "source /opt/ros/jazzy/setup.bash && ros2 topic list && echo '---' && gz sim --version"
```

### 🛑 Stop Everything

```bash
docker compose down
```

## Testing ROS2 and Gazebo

### Docker-in-Docker Setup

**Using the helper script (easiest):**

```bash
# Interactive shell in inner container
./did.sh

# Run commands directly
./did.sh "ros2 topic list"
./did.sh "gz sim --version"
./did.sh "ros2 run demo_nodes_cpp talker"
```

**Manual method:**

```bash
# Quick test - ROS2 topics and Gazebo version
docker exec ubuntu22-dind docker exec ros2-gazebo-inner bash -c "source /opt/ros/jazzy/setup.bash && ros2 topic list && echo '---' && gz sim --version"

# Run ROS2 talker demo
docker exec ubuntu22-dind docker exec ros2-gazebo-inner bash -c "source /opt/ros/jazzy/setup.bash && ros2 run demo_nodes_cpp talker"
```

**Inside the ROS2 container (interactive):**

```bash
# Use the helper script
./did.sh

# Or manually: First access the outer container, then inner
docker exec -it ubuntu22-dind bash
docker exec -it ros2-gazebo-inner bash

# Now inside the container, the ROS2 environment is auto-sourced
ros2 topic list
gz sim --version
ros2 run demo_nodes_cpp talker
ros2 pkg list
```


## Detailed Usage

### Docker-in-Docker Commands

```bash
# Manual startup (alternative to start-both.sh)
docker compose up -d

# 🚀 Access inner container with helper script
./did.sh

# Run commands in inner container
./did.sh "ros2 topic list"
./did.sh "gz sim --version"

# Manual access - outer container (Ubuntu 22.04)
docker exec -it ubuntu22-dind bash

# From inside outer container, access inner container (Ubuntu 24.04)
docker exec -it ros2-gazebo-inner bash

# One-liner from host to access inner container
docker exec -it ubuntu22-dind docker exec -it ros2-gazebo-inner bash

# Manual command execution in inner container
docker exec ubuntu22-dind docker exec ros2-gazebo-inner bash -c "source /opt/ros/jazzy/setup.bash && ros2 topic list && echo '---' && gz sim --version"

# Check Docker status inside outer container
docker exec ubuntu22-dind docker ps
```


## Workspace Sharing

The `./workspace` directory on your host is mounted to `/workspace/shared` in the outer container. You can use this to share files between all layers.

## Display Configuration (for Gazebo GUI)

To run Gazebo with GUI support, you need to configure X11 forwarding:

### On Linux Host:

```bash
# Allow X11 connections
xhost +local:docker

# Run with display
docker run -it --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  ros2-gazebo:latest
```

## Useful Commands

### Rebuild Containers

```bash
# Rebuild entire setup
docker compose build --no-cache

# Rebuild just the inner container (from inside outer container)
docker exec ubuntu22-dind docker build -t ros2-gazebo:latest -f /workspace/Dockerfile.inner /workspace/
```

### View Logs

```bash
# View outer container logs
docker logs ubuntu22-dind

# Follow logs in real-time
docker logs -f ubuntu22-dind

# Check inner container logs from inside outer
docker exec ubuntu22-dind docker logs ros2-gazebo-inner
```

### Clean Up

```bash
# Stop containers
docker compose down

# Stop and remove volumes
docker compose down -v

# Remove all unused Docker resources
docker system prune -a --volumes
```

## Customization

### Modify ROS2 Packages

Edit `Dockerfile.inner` to add additional ROS2 packages:

```dockerfile
RUN apt-get update && apt-get install -y \
    ros-${ROS_DISTRO}-your-package \
    && rm -rf /var/lib/apt/lists/*
```

### Modify Gazebo Models

You can mount additional volumes in the inner container to persist Gazebo models and configurations.

## Troubleshooting

### Docker daemon not starting in outer container

Check logs:
```bash
docker logs ubuntu22-dind
```

### Inner container build fails

Manually build with verbose output:
```bash
docker exec -it ubuntu22-dind bash
cd /workspace
docker build -t ros2-gazebo:latest -f Dockerfile.inner . --progress=plain
```

### ROS2 commands not found

Make sure you source the ROS2 setup:
```bash
source /opt/ros/jazzy/setup.bash
```

## Versions

- **Ubuntu 22.04** (Outer/First Container)
- **Ubuntu 24.04** (Inner/Second Container)
- **ROS2 Jazzy Jalisco** (Latest LTS for Ubuntu 24.04)
- **Gazebo Harmonic** (Latest LTS)
- **ros-gz bridge** (For ROS2-Gazebo integration)

## Scripts

| Script | Description |
|--------|-------------|
| `start-both.sh` | Start the Docker-in-Docker setup (builds and starts both containers) |
| `did.sh` | 🚀 Access the inner container (interactive shell or run commands) |

## Notes

- The outer container runs in privileged mode to allow Docker-in-Docker
- The `workspace/` directory is shared between all containers
- The inner container is automatically built on first startup (takes ~10-15 minutes)
- ROS2 environment is automatically sourced in the inner container
- Use `./did.sh` for easy access - no need to remember complex nested docker commands

#!/bin/bash

# Usage: ./move_docker_data.sh /new/path [/old/path]
# Example: ./move_docker_data.sh /mnt/usb/docker
#          ./move_docker_data.sh /mnt/usb/docker /var/lib/docker

# Parameters
NEW_PATH="$1"
OLD_PATH="${2:-/var/lib/docker}"

# Check parameters
if [ -z "$NEW_PATH" ]; then
  echo "Error: you must specify the new destination directory."
  echo "Usage: $0 /new/path [/old/path]"
  exit 1
fi

# Summary
echo "📦 Moving Docker data"
echo "Old path: $OLD_PATH"
echo "New path: $NEW_PATH"
echo

# Confirmation
read -p "Do you want to proceed? (y/N) " confirm
if [[ ! "$confirm" =~ ^[yY]$ ]]; then
  echo "Operation cancelled."
  exit 0
fi

# Stop Docker
echo "⏹ Stopping Docker..."
sudo systemctl stop docker

# Create new folder
echo "📂 Creating new folder..."
sudo mkdir -p "$NEW_PATH"

# Copy data
echo "📦 Copying data..."
sudo rsync -aP "$OLD_PATH/" "$NEW_PATH/"

# Update daemon.json
echo "🛠 Updating Docker configuration..."
sudo mkdir -p /etc/docker
echo "{ \"data-root\": \"$NEW_PATH\" }" | sudo tee /etc/docker/daemon.json > /dev/null

# Restart Docker
echo "🚀 Restarting Docker..."
sudo systemctl start docker

# Verify
NEW_ROOT=$(docker info 2>/dev/null | grep "Docker Root Dir" | awk -F': ' '{print $2}')
if [ "$NEW_ROOT" == "$NEW_PATH" ]; then
  echo "✅ Docker is now using: $NEW_ROOT"

  # Ask to remove old directory
  read -p "Do you want to delete the old directory to free space? (y/N) " remove_confirm
  if [[ "$remove_confirm" =~ ^[yY]$ ]]; then
    echo "🗑 Removing old directory..."
    sudo rm -rf "$OLD_PATH"
    echo "✅ Old directory removed."
  else
    echo "⚠ Old directory was not removed."
  fi
else
  echo "⚠ Warning: Docker path does not seem updated."
fi
# Move Docker Data Script

A simple Bash script to move Docker's data directory (`data-root`) to a new location.  
Useful for moving Docker images, containers, and volumes to another disk or partition (e.g., USB drive, SSD) — particularly handy for Raspberry Pi setups with limited space.

## Features

- Takes a **new destination path** as required argument.
- Accepts an **optional old path** (defaults to `/var/lib/docker`).
- Stops Docker before moving data to prevent corruption.
- Copies all data safely using `rsync` (preserves permissions, symlinks, etc.).
- Updates Docker configuration (`/etc/docker/daemon.json`).
- Restarts Docker and verifies the new data path.
- Optionally removes the old data directory to free space.

---

## Requirements

- Linux system with **Docker** installed (tested on Raspberry Pi OS and Ubuntu).
- `rsync` installed.
- `sudo` privileges.

---

## Usage

```bash
chmod +x move_docker_data.sh
./move_docker_data.sh /new/path [/old/path]
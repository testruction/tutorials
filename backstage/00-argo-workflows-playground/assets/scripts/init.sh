#!/usr/bin/env bash
set -euo pipefail
# Start time of the initialization, for the startup statistics (playground-status)
date +%s > /ks/.init_started
sh -c "$(curl --location https://taskfile.dev/install.sh)" -- -d -b /usr/local/bin
task --taskfile "${HOME}/Taskfile.yaml"

#!/usr/bin/env bash
set -euo pipefail

function wait_until_done()
{
    MESSAGE="${1}"
    FILE_TO_WATCH="${2}"
    echo -n "${MESSAGE}"
    while [ ! -f "${FILE_TO_WATCH}" ]; do
        echo -n '.'
        sleep 1;
    done;
    echo " DONE"
}

# waits for background init to finish

rm $0

clear

echo "Stop unsused services to save memory"
sudo systemctl stop docker

clear

wait_until_done "Upgrading Helm." /ks/.helm_finished
wait_until_done "Installing the Argo Workflows command line." /ks/.argo-cli_finished
wait_until_done "Configuring the LoadBalancer IP address pool." /ks/.lb-pool_finished
wait_until_done "Deploying Argo Workflows." /ks/.argo-workflows_finished
wait_until_done "Starting the delivery, operations and agentic workflows." /ks/.demo_finished
wait_until_done "Deploying Backstage." /ks/.backstageapp_finished

# Startup statistics and status, also available with: playground-status
playground-status

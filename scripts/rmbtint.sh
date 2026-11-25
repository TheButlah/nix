#!/usr/bin/env bash

set -Eeuxo pipefail

sudo systemctl stop bluetooth.service
sudo modprobe -r btintel_pcie
sudo modprobe btintel_pcie
sudo systemctl start bluetooth.service

#!/usr/bin/env bash

set -Eeuxo pipefail

sudo systemctl stop bluetooth.service
sudo modprobe -r hci_bcm4377
sudo modprobe hci_bcm4377
sudo systemctl start bluetooth.service

#!/usr/bin/env bash
set -euo pipefail

# Week 8: Create BrightPath groups, test user, lock down HR folder, and archive IT logs
sudo groupadd -f hr
sudo groupadd -f finance
id alice &>/dev/null || sudo useradd -m -s /bin/bash -G hr alice

sudo chown -R gilbert:hr /opt/brightpath/hr
sudo chmod -R 770 /opt/brightpath/hr

tar -czvf /opt/brightpath/it/archive/logs-backup.tar.gz -C /opt/brightpath/it logs
tar -tzvf /opt/brightpath/it/archive/logs-backup.tar.gz

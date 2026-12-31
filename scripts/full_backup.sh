#!/bin/bash

backup_date=$(date +%F_%H-%M)

./scripts/backup_database.sh backup "backup/$backup_date.dump" production
./scripts/backup_uploads.sh backup "backup/$backup_date.tar.gz" production

#!/usr/bin/env bash
set -euo pipefail

KEY_FILE="${1:-$(terraform output -raw generated_key_path 2>/dev/null || true)}"
EC2_IP="$(terraform output -raw ec2_public_ip)"
RDS_HOST="$(terraform output -raw rds_endpoint)"
RDS_PORT="$(terraform output -raw rds_port)"
DB_USER="$(terraform output -raw db_username)"
DB_NAME="$(terraform output -raw db_name)"

if [[ -z "${KEY_FILE}" || ! -f "${KEY_FILE}" ]]; then
  echo "Usage: $0 <path-to-private-key.pem>"
  echo "Could not find SSH private key automatically."
  exit 1
fi

echo "Connecting to RDS (${RDS_HOST}:${RDS_PORT}/${DB_NAME}) via EC2 (${EC2_IP})..."
ssh -t -i "${KEY_FILE}" "ec2-user@${EC2_IP}" \
  "mysql -h '${RDS_HOST}' -P '${RDS_PORT}' -u '${DB_USER}' -p '${DB_NAME}'"

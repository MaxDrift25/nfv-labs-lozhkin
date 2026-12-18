#!/usr/bin/env bash
set -euo pipefail
source scripts/rest-functions.sh
for f in flows/s1-*.json flows/s2-*.json; do
  id=$(basename "$f" .json); sw=${id:1:1}; put_flow "$sw" "$STUDENT-$id" "$f"
done
# ACL применяется отдельно на этапе 4.1:
# put_flow 1 "$STUDENT-acl-icmp-h3" flows/acl-icmp-h3.json

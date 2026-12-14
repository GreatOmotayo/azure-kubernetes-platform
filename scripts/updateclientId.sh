#!/usr/bin/env bash
set -euo pipefail

# Resolve the repo root relative to this script's location,
# so this works whether you run it as ./scripts/populate.sh
# or from inside scripts/ directly.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
TARGET_FILE="$REPO_ROOT/kubernetes/rbac/application-serviceaccount.yaml"

RESOURCE_GROUP="rg-aks-kubernetes-development"
IDENTITY_NAME="id-aks-kubernetes-development"

if [[ ! -f "$TARGET_FILE" ]]; then
  echo "Error: $TARGET_FILE not found" >&2
  exit 1
fi

echo "Fetching client ID for identity '$IDENTITY_NAME'..."
CLIENT_ID=$(az identity show \
  --name "$IDENTITY_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --query clientId -o tsv)

if [[ -z "$CLIENT_ID" ]]; then
  echo "Error: az returned an empty client ID — check the identity/resource-group names" >&2
  exit 1
fi

echo "Client ID: $CLIENT_ID"

# Match the specific annotation line and replace its empty value.
# Using -E with a captured prefix keeps this safe even if other
# empty-string annotations exist elsewhere in the file.
sed -i.bak -E \
  "s|(azure\.workload\.identity/client-id: )\"\"|\1\"${CLIENT_ID}\"|" \
  "$TARGET_FILE"

rm -f "${TARGET_FILE}.bak"

# Confirm the substitution actually happened
if grep -q "azure.workload.identity/client-id: \"${CLIENT_ID}\"" "$TARGET_FILE"; then
  echo "Updated $TARGET_FILE with client-id: $CLIENT_ID"
else
  echo "Warning: substitution may not have applied — check $TARGET_FILE manually" >&2
  exit 1
fi
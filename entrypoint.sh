#!/bin/sh
# entrypoint.sh — maps Coolify's DATABASE_URL to the env vars Documenso expects,
# sets the public URL, and delegates to the original start.sh.
set -e

# Map DATABASE_URL (set by Coolify) to Documenso's expected env vars
export NEXT_PRIVATE_DATABASE_URL="${NEXT_PRIVATE_DATABASE_URL:-$DATABASE_URL}"
export NEXT_PRIVATE_DIRECT_DATABASE_URL="${NEXT_PRIVATE_DIRECT_DATABASE_URL:-$NEXT_PRIVATE_DATABASE_URL}"

# Set the public URL for the app
export NEXT_PUBLIC_WEBAPP_URL="${NEXT_PUBLIC_WEBAPP_URL:-http://localhost:3000}"
export NEXT_PRIVATE_INTERNAL_WEBAPP_URL="${NEXT_PRIVATE_INTERNAL_WEBAPP_URL:-http://localhost:3000}"

# Disable telemetry for the POC
export DOCUMENSO_DISABLE_TELEMETRY="${DOCUMENSO_DISABLE_TELEMETRY:-true}"

# Use local file storage for documents (on the persistent volume)
export NEXT_PRIVATE_DOCUMENT_STORAGE_PROVIDER="${NEXT_PRIVATE_DOCUMENT_STORAGE_PROVIDER:-fs}"
export NEXT_PRIVATE_DOCUMENT_STORAGE_LOCAL_ROOT_DIRECTORY="${NEXT_PRIVATE_DOCUMENT_STORAGE_LOCAL_ROOT_DIRECTORY:-/opt/documenso/documents}"

# Ensure the document storage directory exists
mkdir -p "${NEXT_PRIVATE_DOCUMENT_STORAGE_LOCAL_ROOT_DIRECTORY}"

# Use local signing transport (generates self-signed cert on first use)
export NEXT_PRIVATE_SIGNING_TRANSPORT="${NEXT_PRIVATE_SIGNING_TRANSPORT:-local}"

# Disable billing (community edition, no Stripe)
export NEXT_PUBLIC_FEATURE_BILLING_ENABLED="${NEXT_PUBLIC_FEATURE_BILLING_ENABLED:-}"

# Run the original start script (migrations + server)
exec sh /app/apps/remix/start.sh

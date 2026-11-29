# Documenso POC — single container with Coolify-managed Postgres (pocs#65).
# The official image runs migrations and starts the server on port 3000.
# Coolify sets DATABASE_URL; Documenso expects NEXT_PRIVATE_DATABASE_URL,
# so we map it in the entrypoint wrapper. Signed certificates are generated
# at first start onto the data_path volume (/opt/documenso).
# generated_secrets: NEXTAUTH_SECRET, NEXT_PRIVATE_ENCRYPTION_KEY,
#   NEXT_PRIVATE_ENCRYPTION_SECONDARY_KEY, ADMIN_PASSWORD.
# Tested with documenso/documenso:v2.22.0.
FROM documenso/documenso:v2.22.0

USER root

# Create the data directory with correct ownership for the nodejs user (UID 1001)
RUN mkdir -p /opt/documenso/documents && chown -R nodejs:nodejs /opt/documenso

# Copy the idempotent admin-claim script (post_deploy)
COPY setup-admin.sh /setup-admin.sh
RUN chmod +x /setup-admin.sh

# Copy the entrypoint wrapper that maps DATABASE_URL to NEXT_PRIVATE_DATABASE_URL
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER nodejs

EXPOSE 3000

ENTRYPOINT ["/entrypoint.sh"]

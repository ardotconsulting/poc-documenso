# poc-documenso

Proof of concept for **Self-Hosting Documenso: Replace DocuSign With Your Own Document Signing Platform**

## Live Demo

- **Demo URL:** https://documenso.poc.ardotconsulting.com
- **Blog post:** https://www.ardotconsulting.com/blog/2026/11/11/self-hosting-documenso-replace-docusign-with-your-own-document-signing-platform/

## Description

Documenso is an open source e-signature platform (AGPL-3.0) with document signing
workflows, templates, team management, and API access. This POC runs the official
`documenso/documenso:v2.22.0` image on a single container with a Coolify-managed
PostgreSQL database.

## Admin Access

The admin account is auto-claimed on first deploy via `setup-admin.sh`:
- **Email:** admin@ardotconsulting.com
- **Password:** see the `ADMIN_PASSWORD` generated secret in Coolify

## Local Run

```bash
docker run -d -p 3000:3000 \
  -e DATABASE_URL=postgres://user:pass@localhost:5432/documenso \
  -e NEXTAUTH_SECRET=$(openssl rand -hex 24) \
  -e NEXT_PRIVATE_ENCRYPTION_KEY=$(openssl rand -hex 24) \
  -e NEXT_PRIVATE_ENCRYPTION_SECONDARY_KEY=$(openssl rand -hex 24) \
  -e ADMIN_PASSWORD=$(openssl rand -hex 24) \
  documenso/documenso:v2.22.0
```

The container runs Prisma migrations on startup, then serves the app on port 3000.


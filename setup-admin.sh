#!/bin/sh
# setup-admin.sh — idempotent admin claim for Documenso POC (pocs#65).
# Documenso gives admin to the first registered user. The signup endpoint
# requires a CSRF token and sends a verification email, which won't work
# without SMTP. Instead, we use Prisma directly to create the admin user
# with a verified email, bypassing the web signup flow.
#
# The image includes node and the Prisma client, so we can run a Node script.
# Safe to run multiple times — if the user already exists, we skip creation.
set -e

ADMIN_EMAIL="${ADMIN_EMAIL:-admin@ardotconsulting.com}"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-changeme}"
ADMIN_NAME="${ADMIN_NAME:-ARDOT Admin}"

echo "setup-admin: checking if admin user exists..."

# Wait for the app to be ready (use wget — busybox in alpine doesn't have curl)
for i in $(seq 1 60); do
  code=$(wget -q -O /dev/null --spider -T 5 http://localhost:3000/api/health 2>/dev/null && echo "200" || echo "000")
  if [ "$code" = "200" ]; then
    echo "setup-admin: app is ready (HTTP $code)."
    break
  fi
  if [ "$i" = "60" ]; then
    echo "setup-admin: app not ready after 300s, continuing anyway."
  fi
  sleep 5
done

# Use a Node script to create/verify the admin user via Prisma client
cd /app/apps/remix
node -e "
const { PrismaClient } = require('@prisma/client');
const { hash } = require('@node-rs/bcrypt');

async function main() {
  const prisma = new PrismaClient();
  try {
    const email = process.env.ADMIN_EMAIL || 'admin@ardotconsulting.com';
    const password = process.env.ADMIN_PASSWORD || 'changeme';
    const name = process.env.ADMIN_NAME || 'ARDOT Admin';

    // Check if user already exists
    const existing = await prisma.user.findFirst({ where: { email: email.toLowerCase() } });
    if (existing) {
      console.log('setup-admin: admin user already exists for ' + email + ', skipping.');
      return;
    }

    // Create user with verified email and a placeholder signature
    const hashedPassword = await hash(password, 12);
    const user = await prisma.user.create({
      data: {
        name: name,
        email: email.toLowerCase(),
        password: hashedPassword,
        signature: 'ARDOT Admin',
        emailVerified: new Date(),
      },
    });

    console.log('setup-admin: admin user created successfully (id=' + user.id + ', email=' + email + ').');
  } catch (err) {
    console.error('setup-admin: error creating admin:', err.message);
  } finally {
    await prisma.\$disconnect();
  }
}

main();
" 2>&1 || echo "setup-admin: node script failed (non-fatal)."

exit 0

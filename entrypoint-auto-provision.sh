#!/bin/sh
set -e

# Start ntfy in the background
ntfy serve --listen-http ":${PORT:-3000}" &
NTFY_PID=$!

# Wait until it's responding before touching the user db
until wget -q --spider "http://localhost:${PORT:-3000}/v1/health" 2>/dev/null; do
  sleep 1
done

# --- Provision admin user ---
if [ -n "$NTFY_ADMIN_USER" ] && [ -n "$NTFY_ADMIN_PASS" ]; then
  if ! ntfy user list | grep -q "^$NTFY_ADMIN_USER "; then
    echo "Creating admin user $NTFY_ADMIN_USER"
    ntfy user add --role=admin "$NTFY_ADMIN_USER" <<EOF
$NTFY_ADMIN_PASS
$NTFY_ADMIN_PASS
EOF
  else
    echo "Updating password for $NTFY_ADMIN_USER"
    ntfy user change-pass "$NTFY_ADMIN_USER" <<EOF
$NTFY_ADMIN_PASS
$NTFY_ADMIN_PASS
EOF
  fi
fi

# --- Provision a regular user (repeat block for more users) ---
if [ -n "$NTFY_USER1" ] && [ -n "$NTFY_PASS1" ]; then
  if ! ntfy user list | grep -q "^$NTFY_USER1 "; then
    echo "Creating user $NTFY_USER1"
    ntfy user add --role=user "$NTFY_USER1" <<EOF
$NTFY_PASS1
$NTFY_PASS1
EOF
  fi
fi

# --- Provision a fixed access token for that user ---
if [ -n "$NTFY_USER1" ] && [ -n "$NTFY_TOKEN1" ]; then
  if ! ntfy token list "$NTFY_USER1" 2>/dev/null | grep -q "$NTFY_TOKEN1"; then
    echo "Creating access token for $NTFY_USER1"
    ntfy token add --label="ci-token" "$NTFY_USER1" || true
    # Note: ntfy generates the token value itself; see caveat below
  fi
fi

wait $NTFY_PID
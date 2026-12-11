#!/usr/bin/env bash
# Checks desk2app's public endpoints. Prints one line per check: OK|FAIL <name> <detail>. Exit 1 if any check fails.
set -u
fail=0
ok()   { echo "OK   $1"; }
bad()  { echo "FAIL $1 $2"; fail=1; }
code() { curl -s -o /dev/null -m 20 --retry 2 --retry-delay 5 -w '%{http_code}' "$@"; }

c=$(code https://desk2app.com/); [ "$c" = 200 ] && ok website || bad website "HTTP $c"
b=$(curl -s -m 20 --retry 2 https://desk2app.com/health); echo "$b" | grep -q '"ok":true' && ok api-health || bad api-health "$b"
b=$(curl -s -m 20 --retry 2 https://desk2app.digeo.nl/health); echo "$b" | grep -q '"ok":true' && ok api-health-app-host || bad api-health-app-host "$b"
h=$(curl -s -i -m 20 --retry 2 -X POST https://desk2app.com/mcp -H 'content-type: application/json' -H 'accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"desk2app-uptime","version":"1"}}}')
echo "$h" | head -1 | grep -q ' 401' && echo "$h" | grep -qi 'www-authenticate: Bearer' && ok mcp-auth-challenge || bad mcp-auth-challenge "$(echo "$h" | head -1)"
b=$(curl -s -m 20 --retry 2 https://desk2app.com/.well-known/oauth-protected-resource/mcp); echo "$b" | grep -q 'authorization_servers' && ok oauth-metadata || bad oauth-metadata "missing authorization_servers"
b=$(curl -s -m 20 --retry 2 https://desk2app.com/.well-known/oauth-authorization-server); echo "$b" | grep -q 'token_endpoint' && ok oauth-server-metadata || bad oauth-server-metadata "missing token_endpoint"
c=$(code https://desk2app.digeo.nl/.well-known/apple-app-site-association); [ "$c" = 200 ] && ok ios-universal-links || bad ios-universal-links "HTTP $c"
c=$(code https://desk2app.com/openapi.json); [ "$c" = 200 ] && ok openapi || bad openapi "HTTP $c"
c=$(code https://desk2app.com/login); [ "$c" = 200 ] && ok dashboard-login || bad dashboard-login "HTTP $c"
exit $fail

# desk2app uptime

[![uptime](https://github.com/desk2app/uptime/actions/workflows/uptime.yml/badge.svg)](https://github.com/desk2app/uptime/actions/workflows/uptime.yml)

Every 15 minutes this repository checks the public endpoints of [desk2app](https://desk2app.com):

| Check | What it verifies |
|---|---|
| website | https://desk2app.com/ returns 200 |
| api-health | https://desk2app.com/health and the app host https://desk2app.digeo.nl/health return `{"ok":true}` |
| mcp-auth-challenge | https://desk2app.com/mcp answers an unauthenticated `initialize` with 401 and an OAuth `WWW-Authenticate` challenge (the expected behaviour) |
| oauth-metadata | OAuth protected-resource and authorization-server metadata are published |
| ios-universal-links | the Apple app-site-association file is served |
| openapi | https://desk2app.com/openapi.json is reachable |
| dashboard-login | https://desk2app.com/login is reachable |

When a check fails, an issue labelled `incident` is opened (and updated on every following failure). It is closed automatically when all checks pass again. See [check.sh](check.sh).

# Clash Royale API backend

Small Node.js 20+ backend that keeps the Supercell developer token off the iOS app.

## Run locally

1. Copy `.env.example` to `.env`.
2. Put your developer token in `SUPERCELL_API_TOKEN` in your local environment. Never commit the real value.
3. Run `npm start`.

The server listens on port 8080 by default.

## Endpoint

`GET /api/players/{playerTag}`

Returns a normalized player summary with the player's tag, name, trophies, and card-level map.

## Deployment

Deploy this folder to a trusted Node.js host. Configure `SUPERCELL_API_TOKEN` as a private environment secret in the hosting dashboard. Do not place it in GitHub source files, Xcode settings committed to the repository, or the iOS binary.

For production, add authentication for app users, rate limiting, request logging with sensitive data redacted, and caching. Restrict CORS to the app's actual web origins if a web client is later introduced.

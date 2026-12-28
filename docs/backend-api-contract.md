# Backend API contract

The iOS app must never contain a Supercell developer API token. The backend owns that secret and calls the official Clash Royale API.

## iOS request

`GET /api/players/{playerTag}`

The player tag is normalized without the leading `#` in the path. Example:

`GET https://YOUR_BACKEND_HOST/api/players/2ABC`

## Normalized response expected by the app

```json
{
  "playerTag": "2ABC",
  "displayName": "Player",
  "trophies": 6500,
  "cardLevels": {
    "26000000": 14
  }
}
```

The current PlayerProfile model stores the account summary. The backend should separately expose a versioned collection endpoint for the full card collection before the deck screen is enabled.

## Backend responsibilities

1. Store the Supercell API token as a server-side secret.
2. Call `GET https://api.clashroyale.com/v1/players/{encodedPlayerTag}` with `Authorization: Bearer ...`.
3. Validate and normalize the player tag.
4. Return only the fields needed by the app.
5. Apply rate limits, short-lived caching, and safe error responses.
6. Never log the API token or return it to the iOS client.

The official API requires a developer token and tag URL encoding. A proxy may be used only after checking its current terms and security implications; the preferred production design is a backend controlled by this project.

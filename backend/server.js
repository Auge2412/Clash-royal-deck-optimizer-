import http from "node:http";

const PORT = Number(process.env.PORT || 8080);
const TOKEN = process.env.SUPERCELL_API_TOKEN || process.env.CLASH_ROYALE_API_KEY;
const API_BASE_URL = "https://proxy.royaleapi.dev/v1";

function send(res, status, body) {
  res.writeHead(status, {
    "content-type": "application/json; charset=utf-8",
    "cache-control": "no-store",
    "access-control-allow-origin": "*"
  });
  res.end(JSON.stringify(body));
}

function normalizeTag(value) {
  return String(value || "").replace(/^#/, "").toUpperCase().replace(/[^0289PYLQGRJCUV]/g, "");
}

const server = http.createServer(async (req, res) => {
  const pathname = new URL(req.url || "/", "http://localhost").pathname;

  if (req.method === "OPTIONS") {
    res.writeHead(204, {
      "access-control-allow-origin": "*",
      "access-control-allow-methods": "GET, OPTIONS",
      "access-control-allow-headers": "Content-Type"
    });
    return res.end();
  }

  if (req.method === "GET" && (pathname === "/" || pathname === "/health")) {
    return send(res, 200, {
      status: "ok",
      service: "clash-royale-deck-optimizer-api",
      apiConfigured: Boolean(TOKEN),
      apiProvider: "Supercell via RoyaleAPI proxy"
    });
  }

  const match = pathname.match(/^\/api\/players\/([^/]+)$/);
  if (req.method !== "GET" || !match) {
    return send(res, 404, { error: "not_found" });
  }

  if (!TOKEN) {
    return send(res, 503, {
      error: "api_not_configured",
      message: "Configure SUPERCELL_API_TOKEN (or CLASH_ROYALE_API_KEY) as a private Railway variable."
    });
  }

  const tag = normalizeTag(decodeURIComponent(match[1]));
  if (tag.length < 3 || tag.length > 15) {
    return send(res, 400, { error: "invalid_player_tag" });
  }

  try {
    const encodedTag = encodeURIComponent("#" + tag);
    const upstream = await fetch(`${API_BASE_URL}/players/${encodedTag}`, {
      headers: { Authorization: `Bearer ${TOKEN}`, Accept: "application/json" },
      signal: AbortSignal.timeout(10000)
    });

    if (upstream.status === 404) return send(res, 404, { error: "player_not_found" });
    if (upstream.status === 403) return send(res, 502, { error: "upstream_access_denied" });
    if (!upstream.ok) return send(res, 502, { error: "upstream_error", upstreamStatus: upstream.status });

    const player = await upstream.json();
    const cardLevels = Object.fromEntries((player.cards || []).map(card => [String(card.id), card.level]));

    return send(res, 200, {
      playerTag: tag,
      displayName: player.name || null,
      trophies: player.trophies ?? null,
      cardLevels
    });
  } catch {
    return send(res, 502, { error: "upstream_unavailable" });
  }
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`Clash Royale API backend listening on port ${PORT}`);
});

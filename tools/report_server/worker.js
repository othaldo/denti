// Denti run-report receiver (Cloudflare Worker + R2).
//
// POST /reports              body: gzip-compressed report JSON (from the game)
// GET  /reports?cursor=...   list stored keys          (Authorization: Bearer READ_TOKEN)
// GET  /reports/<key>        download one report       (Authorization: Bearer READ_TOKEN)
//
// Stored as reports/<player_id>/<YYYY-MM-DD>_<run_id>.json. The worker keeps
// no IP addresses, cookies or request headers; only the report body is stored.

const MAX_COMPRESSED = 512 * 1024;
const MAX_JSON = 4 * 1024 * 1024;
const HEX = /^[0-9a-f]{8,64}$/;
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
  "Access-Control-Max-Age": "86400",
};

const reply = (status, body) =>
  new Response(typeof body === "string" ? body : JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...CORS },
  });

async function gunzip(bytes) {
  const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
  const reader = stream.getReader();
  const chunks = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > MAX_JSON) throw new Error("too large");
    chunks.push(value);
  }
  return new TextDecoder().decode(await new Blob(chunks).arrayBuffer());
}

async function receive(request, env) {
  const length = Number(request.headers.get("Content-Length") || 0);
  if (length > MAX_COMPRESSED) return reply(413, { error: "too large" });
  const bytes = await request.arrayBuffer();
  if (bytes.byteLength === 0 || bytes.byteLength > MAX_COMPRESSED) return reply(413, { error: "too large" });
  let report;
  try {
    report = JSON.parse(await gunzip(bytes));
  } catch {
    return reply(400, { error: "not a gzip JSON report" });
  }
  if (typeof report !== "object" || report === null || !Number.isInteger(report.schema) || typeof report.wave_reached !== "number")
    return reply(400, { error: "not a Denti report" });
  const player = String(report.player_id || "");
  const run = String(report.run_id || "");
  if (!HEX.test(player) || !HEX.test(run)) return reply(400, { error: "missing ids" });
  const day = /^\d{4}-\d{2}-\d{2}/.test(String(report.ended_at)) ? String(report.ended_at).slice(0, 10) : "unknown";
  const key = `reports/${player}/${day}_${run}.json`;
  // Retries after a lost response must not duplicate a run.
  if (await env.REPORTS.head(key)) return reply(200, { stored: key, duplicate: true });
  report.received_at = new Date().toISOString();
  await env.REPORTS.put(key, JSON.stringify(report), { httpMetadata: { contentType: "application/json" } });
  return reply(201, { stored: key });
}

function authorized(request, env) {
  // Secrets piped in from a shell may carry a BOM or trailing line break.
  const token = String(env.READ_TOKEN || "").replace(/^﻿/, "").trim();
  return token.length >= 24 && request.headers.get("Authorization") === `Bearer ${token}`;
}

async function list(url, env) {
  const options = { prefix: "reports/", limit: 1000 };
  if (url.searchParams.get("cursor")) options.cursor = url.searchParams.get("cursor");
  const page = await env.REPORTS.list(options);
  return reply(200, {
    keys: page.objects.map((o) => ({ key: o.key, size: o.size, uploaded: o.uploaded })),
    cursor: page.truncated ? page.cursor : null,
  });
}

async function download(key, env) {
  if (!key.startsWith("reports/") || key.includes("..")) return reply(400, { error: "bad key" });
  const object = await env.REPORTS.get(key);
  if (!object) return reply(404, { error: "not found" });
  return new Response(object.body, { headers: { "Content-Type": "application/json", ...CORS } });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
    if (url.pathname === "/reports" && request.method === "POST") return receive(request, env);
    if (request.method === "GET" && url.pathname.startsWith("/reports")) {
      if (!authorized(request, env)) return reply(401, { error: "unauthorized" });
      if (url.pathname === "/reports") return list(url, env);
      return download(decodeURIComponent(url.pathname.slice(1)), env);
    }
    if (url.pathname === "/" && request.method === "GET") return reply(200, { ok: true, service: "denti-reports" });
    return reply(404, { error: "not found" });
  },
};

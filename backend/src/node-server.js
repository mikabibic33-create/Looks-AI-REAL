// Runs the agent as a plain Node server: `npm start` (reads .env if present).
// Use it on your computer to try the app, or on any Node host.
import http from "node:http";
import { readFileSync, existsSync } from "node:fs";
import { handle } from "./http.js";

if (existsSync(".env")) {
  for (const line of readFileSync(".env", "utf8").split("\n")) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m && process.env[m[1]] === undefined) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
}

const port = Number(process.env.PORT || 8787);
http
  .createServer(async (req, res) => {
    const chunks = [];
    let size = 0;
    for await (const c of req) {
      size += c.length;
      if (size > 5_000_000) { res.writeHead(413).end(); return; }
      chunks.push(c);
    }
    const request = new Request(`http://localhost${req.url}`, {
      method: req.method,
      headers: req.headers,
      body: ["GET", "HEAD"].includes(req.method) ? undefined : Buffer.concat(chunks),
    });
    const response = await handle(request, process.env);
    res.writeHead(response.status, Object.fromEntries(response.headers));
    res.end(Buffer.from(await response.arrayBuffer()));
  })
  .listen(port, () => console.log(`Looks AI face agent on http://localhost:${port}${process.env.MOCK === "1" ? " (mock mode, no keys used)" : ""}`));

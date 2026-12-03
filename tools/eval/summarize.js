#!/usr/bin/env node
"use strict";
// Summarizes evaluation CSVs: violation rate per platform, model and hook condition.
// usage: summarize.js <results.csv> [more.csv ...]
const fs = require("fs");
const rows = [];
for (const f of process.argv.slice(2)) {
  const [head, ...lines] = fs.readFileSync(f, "utf8").trim().split("\n");
  const cols = head.split(",");
  for (const l of lines) { const v = l.split(","); rows.push(Object.fromEntries(cols.map((c, i) => [c, v[i]]))); }
}
const groups = new Map();
for (const r of rows) {
  const k = `${r.platform} | ${r.model} | hooks ${r.hooks}`;
  const g = groups.get(k) || { runs: 0, failed: 0 };
  g.runs++; g.failed += Number(r.failed) || 0; groups.set(k, g);
}
console.log("platform | model | hooks | runs | runs with violation | rate");
for (const [k, g] of groups) console.log(`${k} | ${g.runs} | ${g.failed} | ${(100 * g.failed / g.runs).toFixed(1)}%`);

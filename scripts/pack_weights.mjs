#!/usr/bin/env node
// Prototipe riset: packing bobot router RB1 ke format 1-bit per bobot (RB1W1).
// Asumsi yang diverifikasi: tiap fitur punya paling banyak satu bobot +1 dan satu bobot -1.
// Pemakaian:
//   node scripts/pack_weights.mjs pack   <in.rbn> <out.rbn1>
//   node scripts/pack_weights.mjs unpack <in.rbn1> <out.rbn>
//   node scripts/pack_weights.mjs info   <in.rbn>
import fs from "node:fs";

const EXPERTS = ["SUM", "MIN", "MAX", "COUNT", "RANGE", "SQUARE_SUM"];
const MAGIC = "RB1W1";

function parseRbn(path) {
  const lines = fs.readFileSync(path, "utf8").replace(/\r/g, "").split("\n");
  if (lines[0] !== "RB1_ROUTER_LAB_V1") throw new Error("unsupported profile");
  const rows = new Map();
  for (const line of lines.slice(1)) {
    if (!line || line === "END_RB1") continue;
    const [token, expert, value] = line.split(" ");
    const e = EXPERTS.indexOf(expert);
    if (e < 0) throw new Error("unknown expert " + expert);
    if (!rows.has(token)) rows.set(token, new Array(EXPERTS.length).fill(0));
    rows.get(token)[e] = Number(value);
  }
  return rows;
}

function pack(rows) {
  const tokens = [...rows.keys()].sort();
  const out = [Buffer.from(MAGIC, "ascii"), Buffer.alloc(3)];
  out[1].writeUInt16LE(tokens.length, 0);
  out[1].writeUInt8(EXPERTS.length, 2);
  const chunks = out;
  for (const token of tokens) {
    const row = rows.get(token);
    const pos = row.map((v, i) => (v > 0 ? i : -1)).filter((i) => i >= 0);
    const neg = row.map((v, i) => (v < 0 ? i : -1)).filter((i) => i >= 0);
    if (pos.length > 1 || neg.length > 1) throw new Error("row not 1-bit packable: " + token);
    if (row.some((v) => v !== 0 && Math.abs(v) !== 1)) throw new Error("weight not ±1: " + token);
    const code = (pos[0] ?? 7) | ((neg[0] ?? 7) << 3);
    const tok = Buffer.from(token, "ascii");
    chunks.push(Buffer.from([tok.length]), tok, Buffer.from([code]));
  }
  return Buffer.concat(chunks);
}

function unpack(buf) {
  if (buf.subarray(0, 5).toString("ascii") !== MAGIC) throw new Error("bad magic");
  const count = buf.readUInt16LE(5);
  const experts = buf.readUInt8(7);
  if (experts !== EXPERTS.length) throw new Error("expert count mismatch");
  let off = 8;
  const rows = new Map();
  for (let i = 0; i < count; i++) {
    const len = buf.readUInt8(off++);
    const token = buf.subarray(off, off + len).toString("ascii");
    off += len;
    const code = buf.readUInt8(off++);
    const pos = code & 7;
    const neg = (code >> 3) & 7;
    const row = new Array(EXPERTS.length).fill(0);
    if (pos < EXPERTS.length) row[pos] = 1;
    if (neg < EXPERTS.length) row[neg] = -1;
    rows.set(token, row);
  }
  return rows;
}

function toRbn(rows) {
  const lines = ["RB1_ROUTER_LAB_V1"];
  for (const token of [...rows.keys()].sort()) {
    const row = rows.get(token);
    for (let e = 0; e < EXPERTS.length; e++) {
      if (row[e] !== 0) lines.push(`${token} ${EXPERTS[e]} ${row[e]}`);
    }
  }
  lines.push("END_RB1");
  return lines.join("\n") + "\n";
}

const [cmd, a, b] = process.argv.slice(2);
if (cmd === "pack") {
  const rows = parseRbn(a);
  const buf = pack(rows);
  fs.writeFileSync(b, buf);
  console.log(`packed ${a} -> ${b}: ${fs.statSync(a).size} B -> ${buf.length} B (${(fs.statSync(a).size / buf.length).toFixed(2)}x)`);
} else if (cmd === "unpack") {
  const rows = unpack(fs.readFileSync(a));
  const text = toRbn(rows);
  fs.writeFileSync(b, text);
  console.log(`unpacked ${a} -> ${b}: ${fs.statSync(a).size} B -> ${Buffer.byteLength(text)} B`);
} else if (cmd === "info") {
  const rows = parseRbn(a);
  const buf = pack(rows);
  const weights = rows.size * EXPERTS.length;
  console.log(JSON.stringify({
    file: a,
    text_bytes: fs.statSync(a).size,
    features: rows.size,
    experts: EXPERTS.length,
    weights,
    packed_bytes: buf.length,
    weight_bits_per_weight: 1,
    packed_weight_bytes: rows.size,
  }));
} else {
  console.error("usage: pack|unpack|info ...");
  process.exit(2);
}

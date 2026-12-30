#!/usr/bin/env python3
"""Light load test: 100 sequential requests < 5 s total, RSS < 100 MB, measure CPU."""

import http.client
import json
import os
import statistics
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
import ltc_core as core  # noqa: E402

HOST = os.environ.get("LTC_HOST", "127.0.0.1")
PORT = int(os.environ.get("LTC_PORT", "8795"))
N = int(os.environ.get("LTC_LOAD_N", "100"))
BUDGET_S = float(os.environ.get("LTC_LOAD_BUDGET_S", "5.0"))
RSS_LIMIT_KB = int(os.environ.get("LTC_RSS_LIMIT_KB", str(100 * 1024)))

PAYLOADS = [
    {"text": "README repo publik tonhabits/red-bean-1: dokumentasi open source dengan lisensi Apache-2.0 dan changelog rilis.", "zone": "B"},
    {"text": "Rencana koordinasi internal: catatan rapat sprint membahas roadmap, backlog, dan jadwal review minggu depan.", "zone": "B"},
    {"text": "Hubungi budi.santoso@example.co.id atau 0812-3456-7890, NIK: 3201010101900001, alamat Jl. Merdeka No. 10, Bandung.", "zone": "B"},
    {"text": "Dengan hormat,\nKami sampaikan penawaran kontrak rahasia untuk proyek Anda senilai Rp 150.000.000.\nHormat kami,\nBudi Santoso\nDirektur", "zone": "B"},
]


def token():
    env = os.environ.get("LTC_TOKEN")
    return env.strip() if env else core.load_token()


def health():
    conn = http.client.HTTPConnection(HOST, PORT, timeout=5)
    conn.request("GET", "/healthz")
    resp = conn.getresponse()
    data = json.loads(resp.read().decode())
    conn.close()
    return data


def proc_rss_kb(pid):
    with open("/proc/%d/status" % pid, "r", encoding="utf-8") as f:
        for line in f:
            if line.startswith("VmRSS:"):
                return int(line.split()[1])
    return None


def proc_cpu_ticks(pid):
    with open("/proc/%d/stat" % pid, "r", encoding="utf-8") as f:
        data = f.read()
    rest = data.rsplit(")", 1)[1].split()
    return int(rest[11]) + int(rest[12])


def one_request(tok, payload):
    body = json.dumps(payload).encode("utf-8")
    conn = http.client.HTTPConnection(HOST, PORT, timeout=5)
    t0 = time.perf_counter()
    conn.request("POST", "/v1/process", body=body, headers={
        "Authorization": "Bearer " + tok,
        "Content-Type": "application/json",
    })
    resp = conn.getresponse()
    raw = resp.read()
    dt = time.perf_counter() - t0
    conn.close()
    if resp.status != 200:
        raise RuntimeError("HTTP %d: %s" % (resp.status, raw[:200]))
    return dt


def main():
    tok = token()
    h0 = health()
    pid = int(h0["pid"])
    clk = os.sysconf("SC_CLK_TCK")
    rss_before = proc_rss_kb(pid)
    ticks_before = proc_cpu_ticks(pid)
    for i in range(3):
        one_request(tok, PAYLOADS[i % len(PAYLOADS)])
    latencies = []
    t_start = time.perf_counter()
    for i in range(N):
        latencies.append(one_request(tok, PAYLOADS[i % len(PAYLOADS)]))
    total = time.perf_counter() - t_start
    ticks_after = proc_cpu_ticks(pid)
    rss_after = proc_rss_kb(pid)
    h1 = health()
    cpu_s = (ticks_after - ticks_before) / float(clk)
    lat_ms = sorted(x * 1000.0 for x in latencies)
    p50 = statistics.median(lat_ms)
    p95 = lat_ms[min(len(lat_ms) - 1, int(round(0.95 * (len(lat_ms) - 1))))]
    result = {
        "requests": N,
        "total_s": round(total, 4),
        "rps": round(N / total, 1) if total > 0 else None,
        "latency_ms": {"min": round(lat_ms[0], 3), "p50": round(p50, 3), "p95": round(p95, 3), "max": round(lat_ms[-1], 3)},
        "service_pid": pid,
        "rss_before_kb": rss_before,
        "rss_after_kb": rss_after,
        "rss_health_kb": h1.get("rss_kb"),
        "rss_limit_kb": RSS_LIMIT_KB,
        "cpu_seconds": round(cpu_s, 4),
        "cpu_pct_of_one_core": round(100.0 * cpu_s / total, 2) if total > 0 else None,
        "audit_entries_before": h0.get("audit_entries"),
        "audit_entries_after": h1.get("audit_entries"),
        "audit_chain_ok": h1.get("audit_chain_ok"),
        "budget_s": BUDGET_S,
        "pass_time": total < BUDGET_S,
        "pass_rss": (rss_after or 0) < RSS_LIMIT_KB,
        "pass": bool(total < BUDGET_S and (rss_after or 0) < RSS_LIMIT_KB and h1.get("audit_chain_ok")),
    }
    print(json.dumps(result, indent=2, sort_keys=True))
    return 0 if result["pass"] else 1


if __name__ == "__main__":
    sys.exit(main())

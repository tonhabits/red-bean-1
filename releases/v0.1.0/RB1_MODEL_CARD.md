# Red Bean Model Card — RB1 v0.1.0 "The Seed"

## Model Identity

- **Model:** Red Bean 1 (RB1) — The Seed
- **Version:** 0.1.0
- **Architecture:** Multiclass perceptron router (integer weights, unigram token features) + 6 deterministic arithmetic experts (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM)
- **Release Date:** 2026-12-23 (research artifact; published as GitHub Release v0.1.0)
- **Source Commit:** `26747be` — `github.com/tonhabits/red-bean-1`
- **RBN Profile:** `RB1_ROUTER_LAB_V1` (plain text, LF line endings, no checksum/signature)
- **License:** Apache-2.0 (see `LICENSE`)

## Training

- **Training Method:** Expert induction by enumeration over 6 candidates (must be unique) + multiclass perceptron updates until convergence (max 128 epochs)
- **Training Examples:** 21 base examples (7 instruction groups) + 12 upgrade examples (5 new instruction groups)
- **Data Sources:** `data/train.txt`, `data/upgrade_train.txt` (hand-written)
- **Training Hardware:** CPU only — Windows x64 (MSVC 19.51) and Linux x86_64 (g++ 15.2.0, GitHub Actions)
- **Training Duration:** ~0.14 s wall per `train`/`upgrade` invocation on Windows (process startup included)
- **Random Seed:** none (fully deterministic, no randomness)

## Capabilities

- **Supported Inputs:** integer sequences (up to 65,536 values, each ±1,000,000), ASCII PBM P1 images (row black-pixel counts), text instructions (≤512 chars)
- **Supported Outputs:** expert label + integer result + router margin, or `UNKNOWN`
- **Supported Operations:** SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM
- **Supported Languages:** exact lowercase tokens (case-insensitive); no stemming, synonyms, or grammar

## Evaluation

- **Known Task Accuracy:** 12/12 (100%) base hold-out; 11/11 (100%) upgrade validation; 12/12 (100%) retention after upgrade
- **Unknown Rejection:** negation (`jangan`/`bukan`/`tidak`/`not`) → `UNKNOWN`; conflicting mixed instructions → `UNKNOWN`; unknown tokens → `UNKNOWN`
- **Coverage:** 100% on validation sets; 0% for unseen vocabulary (`jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min`)
- **Selective Accuracy:** 100% on validation sets (correct / (correct + incorrect))
- **Generalization:** not demonstrated — dataset is tiny and word-exact; a dictionary baseline matches 100%
- **Forgetting:** 0 on the 12-example retention set (not a heavy forgetting test; upgrade tokens are disjoint)

## Efficiency

- **Model Size:** 248 bytes (base, 7 features / 14 nonzero weights); 383 bytes (upgraded, 12 features / 24 nonzero weights)
- **Active Weights:** 14 (base) / 24 (upgraded)
- **Peak RSS:** ~3.5 MB sampled working set (Windows x64, 12,000-request stream)
- **Peak VRAM:** 0 (CPU only)
- **P50 Latency:** not measured separately; stream throughput ~39,000 requests/s (12,000 requests in 307 ms, Windows x64, output redirected to file)
- **P95 Latency:** not measured
- **Energy Per Task:** not measured

## Privacy

- **Network Requirement:** none for core (offline)
- **Persistent Data:** only the `.rbn` model file
- **Training Retention:** none (no telemetry)
- **User Controls:** local files; no accounts, no API keys

## Limitations

- **Known Failure Cases:** `jumlah`, `sum`, `jumlahkanlah`, `tambah`, `total`, `max`, `min` → `UNKNOWN`; `piksel` routes to SUM (no separate visual expert); PBM row-count encoding is lossy; no confidence calibration (margin is not probability); no checksum/signature in `.rbn`
- **Unsupported Tasks:** natural-language understanding, generation, composition of operations, logic, multimodal beyond PBM row counts, concurrency
- **Resource Limits:** MAX_VALUES 65,536; MAX_INSTRUCTION 512; MAX_FEATURES 16,384; MAX_EXAMPLES 10,000; MAX_DATA_BYTES 32 MiB; values ±1,000,000; weights ±1,000,000; PBM ≤ 4096×4096 and ≤ 4,000,000 pixels

## Reproducibility

- **Build Commands:** `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --parallel 2`
- **Test Commands:** `ctest --test-dir build -C Release --output-on-failure`; `bash scripts/verify.sh`
- **Dataset Version:** `data/` @ commit `26747be`
- **Benchmark Version:** RB1 v0.1.0 smoke suite (21 train + 12 validation + 12 upgrade train + 11 upgrade validation + T07/T08 acceptance tests)

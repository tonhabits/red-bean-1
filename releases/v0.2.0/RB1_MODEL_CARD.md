# Red Bean Model Card — RB1 v0.2.0 "Fifteen Experts"

## Model Identity

- **Model:** Red Bean 1 (RB1) — v0.2.0 "Fifteen Experts"
- **Version:** 0.2.0
- **Architecture:** Multiclass perceptron router (integer weights, unigram token features + Indonesian affix/alias normalization) + 15 deterministic experts (SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK)
- **Release Date:** 2026-12-28 (research artifact; published as GitHub Release v0.2.0)
- **Source Commit:** `4e652cb` — `github.com/tonhabits/red-bean-1`
- **RBN Profiles:** `RB1_ROUTER_LAB_V1` (plain text, LF line endings), `RB1W2` (binary 4-bit/side, 15 expert; reader accepts 6–15), `RB1W1` legacy (6 expert, 3 bit/sisi)
- **License:** Apache-2.0 (see `LICENSE`)

## Training

- **Training Method:** Expert induction by enumeration over 15 candidates (must be unique) + multiclass perceptron updates until convergence (max 128 epochs)
- **Training Examples:** 30 examples (15 instruction groups) in `data/experts_v3_train.txt`; 19 validation examples in `data/experts_v3_validation.txt`
- **Data Sources:** hand-written instruction/answer pairs; external benchmark data from World Bank API `SP.POP.TOTL` 2019–2023 (`data/worldbank_population_*.txt`)
- **Training Hardware:** CPU only — Linux x86_64 (g++ 14.2.0, CMake 3.31.6) and GitHub Actions
- **Random Seed:** none (fully deterministic, no randomness)

## Capabilities

- **Supported Inputs:** integer sequences (up to 65,536 values, each ±10^12), ASCII PBM P1 images (row black-pixel counts), text instructions (≤512 chars), optional decimal output formatting (`--decimals 0..6`)
- **Supported Outputs:** expert label + integer or decimal result + router margin, or `UNKNOWN`; optional template sentence (C03); HTTP JSON / SSE
- **Supported Operations:** SUM, MIN, MAX, COUNT, RANGE, SQUARE_SUM, PRODUCT, MEAN, MEDIAN, GCD, LCM, MODE, DIFF, PERCENT, RANK
- **Interfaces:** CLI (`train`, `upgrade`, `eval`, `ask`, `stream`, `image`, `pack`/`unpack`, `inspect`/`rbn`, `parse`, `bench`, `lut`, `fuzz`, `core`, `serve`); HTTP OpenAI-compatible `/health`, `/v1/models`, `/v1/chat/completions`, `/v1/completions`, SSE, optional `--api-key`
- **Supported Languages:** Indonesian canonical instructions + aliases/affixes; closed vocabulary (unknown words → `UNKNOWN`)

## Evaluation

- **Known Task Accuracy:** 19/19 (100%) on `data/experts_v3_validation.txt` (text and `RB1W2`); base hold-out 12/12; upgrade validation 11/11; retention 12/12
- **Synthetic Benchmarks:** v0.5/v0.6/v0.7 — 1,320/1,320 per category (11-expert suites)
- **Real Data:** repo aggregates 7/7; World Bank 10 countries 7/7 and 110/110 tasks v2 (including DIFF/PERCENT/MODE/RANK)
- **Unknown Rejection:** negation, conflicting mixed instructions, unknown tokens → `UNKNOWN` (T07/T08/T15/T23)
- **Generalization:** not demonstrated for open vocabulary; closed vocabulary by design (C05 negative result)

## Efficiency

- **Model Size:** 471 bytes text (15 features / 30 nonzero weights); 135 bytes `RB1W2` (15 experts)
- **Binary Size:** 265,848 bytes (Linux x86_64, Release, g++ 14.2.0, 2026-12-28)
- **Peak VRAM:** 0 (CPU only)
- **Latency/Throughput:** see `reports/SERVE_BENCH_V1.md` (historical; not re-measured for v0.2.0)

## Privacy

- **Network Requirement:** none for core (offline)
- **Persistent Data:** only the `.rbn` / `.rbn1` model file
- **Training Retention:** none (no telemetry)
- **User Controls:** local files; optional API key for `serve`

## Limitations

- **Known Failure Cases:** unknown vocabulary → `UNKNOWN`; `MODE` returns 0 when there is no unique mode; `PERCENT` uses the first two values and integer rounding; `RANK` is 0-based; decimal input is not supported (output formatting only); default `MEAN`/`MEDIAN` truncate toward zero; no checksum/signature in `.rbn`
- **Unsupported Tasks:** natural-language understanding, free generation, composition of operations, general reasoning, multimodal beyond PBM row counts
- **Resource Limits:** MAX_VALUES 65,536; MAX_INSTRUCTION 512; MAX_FEATURES 16,384; MAX_EXAMPLES 10,000; MAX_DATA_BYTES 32 MiB; values ±10^12; weights ±1,000,000; decimals 0..6; PBM ≤ 4096×4096 and ≤ 4,000,000 pixels

## Reproducibility

- **Build Commands:** `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --parallel 2`
- **Test Commands:** `ctest --test-dir build -C Release --output-on-failure`; `bash scripts/verify.sh`
- **Dataset Version:** `data/` @ commit `4e652cb`
- **Benchmark Version:** `verify.sh` T07–T24; benchmark v0.5–v0.7; World Bank tasks v2

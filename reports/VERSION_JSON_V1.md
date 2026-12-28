# T41 — `rb1 version --json` (2026-12-28)

## Perubahan

- `rb1 version [--json]`: dengan `--json` mencetak
  `{"version":"0.15.0","profiles":["RB1_ROUTER_LAB_V1","RB1W1","RB1W2","RBN3CORE"],"runtime":"C++20 CPU","experts":15}`,
  sejajar dengan `GET /v1/version`; opsi tak dikenal ditolak.

## Bukti (Instabox `tesoci`)

- `tests/accept/T41.sh` → `T41 OK` (versi teks vs JSON, profiles, runtime, experts, opsi tak dikenal, paritas HTTP).
- `bash scripts/verify.sh` → `LULUS T41`, `VERIFIKASI LULUS`, ctest 1/1.

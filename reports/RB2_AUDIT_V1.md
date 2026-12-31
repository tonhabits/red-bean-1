# Audit Validasi Menyeluruh RB2

- Waktu (UTC): 2026-12-31T22:31:23Z
- Commit: 716d4b9
- Sistem: Linux x86_64
- Sumber angka: `scripts/audit_validation.sh` (tanpa angka manual)

## Ringkasan

Status: **LULUS** — seluruh pemeriksaan di bawah OK.

## Hasil pemeriksaan

| Pemeriksaan | Hasil | Status |
|---|---|---|
| ctest | 100% tests passed, 0 tests failed out of 1 | OK |
| Benchmark lintas sumber v17 | 2207/2207 sources=21 | OK |
| Ukuran artefak B4 (total/batas) | 854653/34603008 | OK |
| Checksum rilis (direktori) | 78 | OK |
| Drift OpenAPI | OPENAPI_OK paths=16 version=0.78.0 | OK |

## Catatan

- `verify.sh` (tes penerimaan T07–T122) dijalankan terpisah sebelum audit ini; skrip ini tidak
  mengulanginya agar tidak membangun ulang biner.
- Benchmark memakai biner yang diberikan lewat `RB1` dan model v3 yang dilatih ulang oleh
  masing-masing skrip benchmark; angka ekspektasi dihitung terpisah dengan awk.
- Audit tidak mengubah kode atau berkas rilis; semua keluaran antara ada di folder kerja.

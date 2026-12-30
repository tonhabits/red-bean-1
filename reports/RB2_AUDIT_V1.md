# Audit Validasi Menyeluruh RB2

- Waktu (UTC): 2026-12-30T22:21:46Z
- Commit: 8b8f6b3
- Sistem: Linux x86_64
- Sumber angka: `scripts/audit_validation.sh` (tanpa angka manual)

## Ringkasan

Status: **LULUS** — seluruh pemeriksaan di bawah OK.

## Hasil pemeriksaan

| Pemeriksaan | Hasil | Status |
|---|---|---|
| ctest | 100% tests passed, 0 tests failed out of 1 | OK |
| Benchmark lintas sumber v12 | 1657/1657 sources=16 | OK |
| Ukuran artefak B4 (total/batas) | 837445/34603008 | OK |
| Checksum rilis (direktori) | 67 | OK |
| Drift OpenAPI | OPENAPI_OK paths=16 version=0.67.0 | OK |

## Catatan

- `verify.sh` (tes penerimaan T07–T113) dijalankan terpisah sebelum audit ini; skrip ini tidak
  mengulanginya agar tidak membangun ulang biner.
- Benchmark memakai biner yang diberikan lewat `RB1` dan model v3 yang dilatih ulang oleh
  masing-masing skrip benchmark; angka ekspektasi dihitung terpisah dengan awk.
- Audit tidak mengubah kode atau berkas rilis; semua keluaran antara ada di folder kerja.

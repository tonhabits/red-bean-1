# Parsing Masukan Desimal RB1 v1 (2026-12-28)

Menutup kesenjangan "parser angka masih integer" yang tersisa setelah format keluaran desimal.
Dengan `--decimals N` (1–6), nilai masukan boleh memakai titik desimal, misalnya `1.5 2.5`.

## Antarmuka

- CLI: `rb1 ask <model> <instruksi> "<nilai desimal>" --decimals N [--sentence]`
- CLI: `rb1 stream <model> --decimals N` (baris `instruksi | nilai`)
- CLI: `rb1 core <EXPERT> "<nilai desimal>" --decimals N`
- HTTP: `rb1 serve <model> --decimals N` atau body JSON `"decimals": N`; prompt
  `"<instruksi> | <nilai>"` maupun `"<instruksi> <nilai>"` menerima angka desimal.
- Tanpa titik desimal pada masukan, perilaku lama tidak berubah (termasuk default integer).

## Semantik

- Nilai diparse sebagai fixed-point dengan skala `10^N`; maksimal `N` digit pecahan.
- Batas nilai: `|nilai| <= 10^12 / 10^N` (nilai terskala tetap `<= 10^12`), sehingga jaminan
  overflow expert yang ada tetap berlaku.
- Hasil diformat dengan `N` digit desimal:
  - Linear (SUM, MIN, MAX, RANGE, MEAN, MEDIAN, DIFF, MODE, GCD, LCM): dihitung pada nilai
    terskala; MEAN/MEDIAN dibulatkan setengah menjauhi nol.
  - PRODUCT, SQUARE_SUM: dihitung pada skala `10^(2N)` lalu dibulatkan ke `N` digit.
  - COUNT, PERCENT, RANK: hasil integer dikalikan skala lalu diformat `N` digit.
- Kalimat templat menampilkan nilai asli yang dirapikan (mis. `1.5, 2.5`).
- Error domain: `Decimal input requires --decimals N (1..6)` bila ada titik desimal tanpa
  `--decimals >= 1`; `Too many decimal digits (max N)`; `Invalid number: ...`;
  `Input value outside supported range`.

## Contoh

| Perintah | Keluaran |
|---|---|
| `mean 1.5 2.5 --decimals 2 --sentence` | `RESULT=2.00`; `SENTENCE=rata-rata data 1.5, 2.5 adalah 2.00` |
| `jumlahkan 1.25 2.5 --decimals 2` | `RESULT=3.75` |
| `product 1.5 2.5 --decimals 2` | `RESULT=3.75` |
| `energi 1.5 2.5 --decimals 2` | `RESULT=8.50` |
| `median 1.5 2.5 --decimals 1` | `RESULT=2.0` |
| `persen 1.5 4.5 --decimals 2` | `RESULT=33.00` |
| `peringkat 30.5 10.2 20.1 --decimals 1` | `RESULT=2.0` |
| `modus 1.5 2.5 2.5 --decimals 1` | `RESULT=2.5` |
| `selisih 4.5 9.25 --decimals 2` | `RESULT=-4.75` |
| `gcd 1.5 2.5 --decimals 1` | `RESULT=0.5` |
| `lcm 1.5 2.5 --decimals 1` | `RESULT=7.5` |

## Bukti

- Tes penerimaan: `tests/accept/T25.sh` — CLI ask/stream/core, HTTP dengan/tanpa bar, override
  `decimals`, SSE, error domain, batas nilai, dan regresi masukan integer.
- `bash scripts/verify.sh` → `VERIFIKASI LULUS` termasuk `T25 OK`.

## Batasan

- Pemisah desimal adalah titik (`.`); koma tetap dianggap pemisah nilai.
- Nilai terskala dibatasi `10^12`, jadi `N` besar membatasi magnitudo masukan.
- PRODUCT/SQUARE_SUM pada masukan desimal besar dapat melempar overflow karena dihitung pada
  skala `10^(2N)`.
- `eval` dataset tetap integer.

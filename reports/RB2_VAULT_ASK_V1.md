# T74 — `rb1 vault ask` (routing lintas berkas vault, slice B3 RB2, 2026-12-29)

## Perubahan

- `rb1 vault ask <vault.idx> <instruction> <numbers> [--json] [--decimals N] [--fuzzy] [--synonyms]`
  menjawab satu instruksi dengan menguatkan `BASE` dan semua `LINK` di vault:
  - vault divalidasi lewat `load_vault`; setiap berkas (`BASE` lalu `LINK` berurutan) dimuat dengan
    `Router::load`;
  - tiap model memprediksi instruksi (`predict_opt_in`); model yang tidak mengenal dilewati;
  - pemenang = margin tertinggi; seri dimenangkan model yang lebih awal (`BASE` lebih dulu, lalu
    urutan `LINK`) sehingga deterministik;
  - hasil dihitung dengan expert pemenang (`format_input_result`), `answer`/`sentence` memakai
    `format_answer`/`format_sentence_field` yang sama dengan `rb1 ask --json`;
  - keluaran teks: `EXPERT=… RESULT=… ROUTER_MARGIN=… SOURCE=<path>` atau `UNKNOWN`;
  - keluaran JSON: `answer`, `sentence`, `expert`, `result`, `margin`, `known`, `source`
    (`source` = path relatif berkas pemenang di vault, kosong bila `UNKNOWN`).

## Bukti (Instabox `tesoci`)

`tests/accept/T74.sh` → `T74 OK`:

- model `BASE` saja tidak mengenal instruksi baru `add` (`UNKNOWN`); `rb1 vault ask` menjawab
  `EXPERT=SUM RESULT=93 ROUTER_MARGIN=… SOURCE=derived.rbn` setelah `LINK derived.rbn` ditambahkan
  lewat `rb1 vault derive`;
- JSON `vault ask` valid: `known=true`, `expert=SUM`, `result=93`, `source=derived.rbn`,
  `answer` berawalan `EXPERT=SUM RESULT=93 ROUTER_MARGIN=`, `sentence` terisi, `margin` integer;
- instruksi dasar `jumlahkan 2 3 4` tetap benar (`EXPERT=SUM RESULT=9`, sumber `base.rbn` atau
  `derived.rbn` sesuai margin);
- instruksi asing `halo` → `UNKNOWN` (teks) dan `known=false`, `source=""` (JSON);
- `--decimals 2` pada `mean 1 2` → `RESULT=1.50` dari `derived_v3.rbn`;
- dua pemanggilan identik menghasilkan keluaran identik (deterministik);
- ditolak: opsi asing, argumen kurang, vault hilang.

## Catatan

- Ini wujud "saling menguatkan antar-berkas": `BASE` tetap menjawab instruksi lamanya, `LINK`
  turunan menjawab fakta baru, dan satu antarmuka `vault ask` memilih jawaban bermargin tertinggi.
- Belum ada endpoint HTTP `vault ask` dan belum ada penulisan otomatis dari jawaban `ask`/`serve`.

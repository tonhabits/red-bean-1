# Rencana RB2 v1 (dokumen saja, 2026-12-28)

Dokumen perencanaan; **tidak ada kode atau PR di repo RB2** sampai owner menyatakan RB1 clear dan
memberi arahan. Tujuannya merapikan pertanyaan yang harus dijawab sebelum RB2 dimulai.

## 1. Titik awal dari RB1

- 11 expert deterministik + router 1-bit (`RB1W2`), templat kalimat (C03), server HTTP.
- Batasan RB1: kosakata instruksi tertutup, tanpa benchmark AA/Epoch-style, MEAN/MEDIAN truncation.

## 2. Pertanyaan yang harus dijawab owner

1. **Ruang lingkup RB2**: apakah RB2 = "router + basis pengetahuan relatif" (data/RBN saling
   menguatkan) atau fase pembelajaran berbobot non-1-bit?
2. **Promotion gate**: metrik apa yang menandai RB1 → RB2 (mis. benchmark dataset nyata tertentu,
   jumlah keluarga instruksi, ukuran artefak)?
3. **Batas artefak**: apakah `RB1W2` tetap jadi format acuan RB2 atau diganti format baru?
4. **Model/agen**: apakah RB2 memakai LLM eksternal sebagai pembangkit data atau tetap deterministik?

## 3. Kandidat paket kerja RB2 (belum disetujui)

- **B1**: spesifikasi format vault relatif (hubungan antar-RBN) + validasi deterministik.
- **B2**: benchmark tugas nyata lintas sumber (World Bank/statistik) dengan jawaban terverifikasi.
- **B3**: mekanisme penguatan data (fakta turunan disimpan kembali) di atas format RB1.
- **B4**: evaluasi biaya/ukuran artefak vs RB1 (batas 33 MB tetap harus dibuktikan, bukan diklaim).

## 4. Prasyarat

- RB1 dinyatakan clear oleh owner (lihat `reports/RB1_READINESS_V1.md`).
- Keputusan C05 (kosakata tertutup) dipahami sebagai batasan yang diwarisi RB2.

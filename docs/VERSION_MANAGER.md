# Version Manager & Launcher `rb1-manager`

`rb1-manager` memasang, memilih, berpindah, dan memasang ulang versi `rb1` dari GitHub
Release (atau arsip lokal), dengan verifikasi SHA256 dan smoke test `rb1 --version`.
**Data pengguna tidak pernah disentuh** oleh `use`/`switch`/`reinstall`/`remove`.

## Tata letak

```
$RB1_VM_HOME/                      (default: ~/.local/share/rb1)
├── versions/<versi>/              biner rb1 + data bawaan + manifest.txt (sha256, waktu, sumber)
├── current -> versions/<versi>    symlink versi aktif (atomik saat switch)
└── data/                          DATA PENGGUNA (aman): models/*.rbn, catatan, dll.
    └── models/
```

## Perintah

| Perintah | Fungsi |
| --- | --- |
| `rb1-manager list` | daftar versi terpasang (`*` = aktif) + sha256 singkat |
| `rb1-manager install <ver>` | unduh `rb1-v<ver>-linux-x86_64.tar.gz` + `.sha256` dari GitHub Release, verifikasi, ekstrak, smoke test |
| `rb1-manager use <ver>` (alias `switch`) | pindahkan versi aktif (symlink `current`) |
| `rb1-manager reinstall <ver>` | pasang ulang versi (unduh + verifikasi + ekstrak); data aman; jika versi aktif, `current` tetap menunjuk ke sana |
| `rb1-manager remove <ver>` | hapus versi non-aktif; data aman; versi aktif ditolak |
| `rb1-manager current` | cetak versi aktif |
| `rb1-manager run -- <args>` | jalankan `rb1` versi aktif (launcher) |
| `rb1-manager path` | path biner versi aktif |
| `rb1-manager remote` | daftar tag rilis dari GitHub API |
| `rb1-manager doctor` | ringkasan home, versi aktif, jumlah versi, jumlah berkas data + checksum data |

## Variabel lingkungan

- `RB1_VM_HOME` — root manager (default `${XDG_DATA_HOME:-$HOME/.local/share}/rb1`).
- `RB1_VM_SOURCE` — direktori arsip rilis lokal (`rb1-v<ver>-linux-x86_64.tar.gz` + `.sha256`) untuk pemakaian offline/tes.
- `RB1_VM_REPO` — repo GitHub (default `tonhabits/red-bean-1`).

## Keamanan & kejujuran

- Setiap arsip diverifikasi SHA256 terhadap berkas `.sha256` rilis sebelum diekstrak; checksum
  rusak → `GAGAL: checksum SHA256 tidak cocok` dan versi lama tidak diubah.
- Ekstraksi ke direktori staging lalu `mv` atomik; `current` diganti dengan `ln -sfn`.
- `data/` hanya dibuat (`mkdir -p`) dan tidak pernah dihapus/ditimpa oleh operasi versi.
- Tes penerimaan: `tests/accept/T125.sh` (10 kelompok skenario: install, switch, reinstall,
  remove, data utuh, checksum rusak, doctor, `.desktop`, workflow rilis).
- Bukti nyata: `rb1-manager install 0.81.0` dari GitHub Release v0.81.0 → sha256
  `5c5b68eeb636714abfbf51b872f183980e371c5b2a5a0e0b2b1cddd105abc02d`, `run -- --version`
  → `Red Bean 1 v0.81.0`, `doctor=OK`.

## Launcher desktop

`packaging/rb1.desktop` (`Name=Red Bean 1`, `Icon=rb1`, `Exec=rb1-manager run -- selftest`)
disalin ke arsip rilis di `share/applications/rb1.desktop` bersama ikon
`share/icons/rb1.png` + `rb1.ico`. Untuk memasang di menu aplikasi Linux:

```bash
install -Dm644 share/applications/rb1.desktop ~/.local/share/applications/rb1.desktop
install -Dm644 share/icons/rb1.png ~/.local/share/icons/hicolor/256x256/apps/rb1.png
```

`rb1` adalah CLI/HTTP (bukan aplikasi GUI), sehingga entri `.desktop` berjalan di terminal.

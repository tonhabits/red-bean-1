# Instabox MCP — Setup Aman untuk Capy

Status: **DRAFT** — 2026-12-26.

## Yang perlu dibuat
1. **API key Instabox** (`ibk_...`) dengan scope minimal:
   - `machines:read`
   - `machines:write`
   - `images:read`
   - `images:write`
   - tambah `machines:delete` hanya jika perlu menghapus machine.
2. **MCP server di Capy**:
   - Buka **Settings → MCP & plugins → Add server → MCP server**.
   - URL: `https://api.instabox.sh/mcp`
   - Transport: **Streamable HTTP**
   - Authentication: **API key**
   - Header: `X-API-Key` = nilai key `ibk_...` (atau `Authorization` = `Bearer ibk_...`)
   - Owner: **Only you** (atau Organization bila ingin semua member)
   - Project: **REDB** (atau All projects)
   - Key: `instabox` → tool menjadi `instabox__list_machines`, `instabox__exec`, dst.
   - Simpan, lalu **Test connection**.

## Yang boleh dikirim ke chat / saya
- Konfirmasi "MCP server sudah ditambahkan".
- Nama key/label (mis. `capy-mcp`), scope yang dipilih, nama workspace/org.
- Nama atau ID machine Instabox (mis. `rb1` / `m_...`) bila ingin saya memakai machine tertentu.
- Status/error dari **Test connection** — tanpa nilai key.

## Yang TIDAK boleh dikirim ke chat / repo / log
- Nilai API key `ibk_...` (jangan pernah).
- Nilai `INSTABOX_API_KEY` di environment atau GitHub Secrets.
- Token GitHub, token model provider, atau isi `~/.instabox`/kredensial lain.

## Cara saya memverifikasi tanpa melihat key
Setelah MCP terhubung, saya panggil tool MCP dari thread ini:
- `instabox__list_machines` → melihat daftar machine.
- `instabox__get_usage` → melihat usage/limit.
- `instabox__exec` → menjalankan perintah di machine.
Key tetap di konfigurasi MCP Capy (terenkripsi), tidak pernah masuk ke prompt atau argumen tool.

## Alternatif bila tidak ingin MCP
- Set `INSTABOX_API_KEY` sebagai **project/thread environment variable** di Capy; saya hanya melihat nama variabel, bukan nilainya. Tapi MCP lebih bersih karena key tidak perlu ada di environment mesin.
- Atau pakai CLI/API Instabox dari laptop dengan `INSTABOX_API_KEY` di shell Anda sendiri.

## Catatan keamanan
- API key Instabox tidak bisa membuat key lain, tetapi bisa membuat/menghapus machine sesuai scope. Mulai dari scope minimal.
- Jangan pakai key yang sama untuk dashboard/browser; dashboard memakai GitHub Actions proxy dengan secret `INSTABOX_API_KEY` di GitHub.
- Rotasi key bila pernah terekspos; hapus key lama di dashboard Instabox.

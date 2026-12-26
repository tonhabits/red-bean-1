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

## API key vs SSH token

- **API key (`ibk_...`)** — dibuat di dashboard → **API keys** (atau `instabox keys create`). Ini kredensial yang dipakai **MCP, REST API, CLI, dan GitHub Actions**. Key milik satu workspace (personal/team) dan punya scope; key tidak bisa membuat key lain (hanya sign-in yang bisa).
- **SSH token (`ibssh_...`)** — dibuat di machine → **Connect → SSH tokens** (atau `instabox ssh-token <machine>`). Bentuknya satu baris `ssh ibssh_...@<host>`; default berlaku 7 hari, bisa diatur sampai 30 hari atau `never`. Fungsinya untuk shell/IDE manual tanpa CLI. Ini **bukan** key untuk MCP/API.
- **Machine identity** — JWT bertanda tangan yang ditambahkan proxy ke request machine → service Anda; bukan untuk MCP.

Jadi halaman **API keys** yang Anda buka sudah benar; yang dibutuhkan MCP adalah API key, bukan SSH token. API key juga diterima CLI/SSH, tetapi SSH token satu baris adalah kredensial terpisah untuk koneksi manual.

## Full access vs Restricted

**Full access tidak diperlukan.** Pilih **Restricted** dengan scope berikut:

| Scope | Untuk apa | Perlu? |
|---|---|---|
| `machines:read` | list/get machine, usage | ya (default) |
| `machines:write` | create/start/stop/pause/resume/exec/files/SSH | ya untuk MCP & workflow |
| `machines:delete` | hapus machine | hanya jika perlu |
| `images:read` | list snapshot | ya jika ingin snapshot |
| `images:write` | save snapshot | ya jika ingin snapshot |
| `images:delete` | hapus snapshot | hanya jika perlu |
| `workspace:admin` | member/invite/Secrets workspace | tidak perlu untuk MCP |

Catatan:
- `machines:write` sudah mencakup read; `images:write`/`images:delete` mencakup read.
- Key terikat ke **workspace yang dipilih di sidebar**. Pastikan workspace itu yang berisi machine `tesoci`; key workspace lain tidak bisa melihat machine tersebut.
- Untuk GitHub Actions secret cukup `machines:read` + `machines:write` (tambah `images:read`/`images:write` jika workflow nanti memakai snapshot).
- **Expires**: pilih 90 hari atau 1 tahun. Jika expired, MCP akan error `expired_key` dan perlu key baru.

## Rekomendasi key jangka panjang (buat sekali, jarang diubah)

| Key | Dipakai untuk | Scope |
|---|---|---|
| `capy-mcp` | MCP server di Capy | `machines:read`, `machines:write`, `machines:delete`, `images:read`, `images:write`, `images:delete` |
| `gha-control` | GitHub secret `INSTABOX_API_KEY` (workflow dashboard) | `machines:read`, `machines:write`, `images:read`, `images:write` |

- Keduanya **Restricted**, bukan Full access; `workspace:admin` tidak dicentang.
- Expires: 1 tahun (atau 90 hari bila ingin lebih ketat); rotasi saat expired.
- Workspace: pilih workspace yang sama dengan machine `tesoci`.
- `machines:delete`/`images:delete` di key MCP dipakai untuk bersih-bersih resource sementara; jangan hapus `tesoci`/`rb1-base` tanpa izin owner (lihat `AUTONOMOUS_LOOP.md`).
- Kalau ingin satu key saja, pakai scope `capy-mcp` untuk keduanya; tidak perlu ubah lagi nanti.

## Yang boleh dikirim ke chat / saya
- Konfirmasi "MCP server sudah ditambahkan".
- Nama key/label (mis. `capy-mcp`), scope yang dipilih, nama workspace/org.
- Nama atau ID machine Instabox (mis. `tesoci` / `m_...`) bila ingin saya memakai machine tertentu.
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

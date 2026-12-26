# Instabox + Capy: Analisis Kapabilitas & Rancangan Loop Otonom Red Bean

Status: **DRAFT / eksplorasi** — 2026-12-26.
Sumber: docs Capy (`docs.capy.ai/automations`, `/captains`, `/integrations/mcp`, `/machines`, `/models-and-pricing`, `/async-work`, `/admin/security`) dan docs Instabox (`instabox.sh/docs`, halaman yang dirujuk di bawah).

## 0. Ringkasan eksekutif

- **Capy Automation** = prompt tersimpan + 1–20 trigger (schedule, GitHub, Slack, webhook, on-demand). Setiap run adalah thread Capy biasa. Bisa `thread_mode: new` (thread baru) atau `single` (satu thread tetap). Bisa pin model, pilih machine size, `max_runs_per_day`, `run_as`, dan `dock`.
- **Capy Captain** = agent jangka panjang yang menjalankan **crew thread**; punya Drive sendiri (`AGENTS.md`, `CREW.md`, `NOTES.md`, skills, reports), melacak pekerjaan sebagai issue, bisa `/goal` dan `/swarm` dengan approval budget. Cocok saat pekerjaan bercabang banyak; untuk sekarang satu thread + automation sudah cukup.
- **Instabox** = Linux VM (Firecracker microVM) untuk agent: 4 vCPU / 8 GiB, 20 GiB disk `/data`, Docker, root, snapshot, SSH, API, MCP, webhooks, CI, secrets, network policy. **Free plan**: 1 machine, 5 snapshot, 100 GiB egress/bulan, idle pause 30 menit tetap, max run mulai 120 menit dan tumbuh sampai 480 menit, cooldown 5 + acak 0–15 menit setelah max run, start 3/menit · 50/jam · 100/hari.
- **Integrasi tanpa plan berbayar Capy**: tambahkan **Instabox MCP server** (`https://api.instabox.sh/mcp`, API key `ibk_...` di header) ke Capy Settings → MCP & plugins. Capy tidak perlu plan berbayar untuk MCP; ini jalur terbersih. Alternatif: CLI/API Instabox dari laptop, `capy dock` di mesin Instabox, atau Instabox CI (`runs-on: instabox-medium`).
- **Loop otonom**: Capy automation (control plane) → Instabox MCP (execution plane) → GitHub repo + ledger (state/evidence). Prompt automation cukup pendek: "Jalankan `docs/research/AUTONOMOUS_LOOP.md`." Protokolnya yang menentukan baca progress → pilih tugas → verify di Instabox → commit/push → update ledger → rekomendasikan tugas berikutnya.

---

## 1. Capy Automation — kapabilitas & batas

### 1.1 Yang bisa dilakukan
- **Trigger** (1–20, OR): `schedule` (cron 5 field + IANA timezone; floor 1 run/5 menit; default delay hingga 5 menit, `exact_time: true` untuk tepat waktu), `github` (PR opened/pushed/merged, comment, review, label, checks, branch_push, workflow_run), `slack` (message/reaction), `incoming_webhook` (dengan triage & coalescing), `on_demand`.
- **Thread mode**: `new` (thread baru tiap run) atau `single` (satu standing thread milik automation; konteks & machine bertahan).
- **Model**: pinned (setiap run pakai model itu) atau unpinned (run di standing thread pakai model thread saat ini; run `new` pakai default principal).
- **Machine**: `machine_size` small–bigguy, atau `dock` (org dock; ditolak untuk `thread_mode: single`).
- **Batas**: `max_runs_per_day` (integer ≥1; kosong = tanpa cap; run yang cancelled/skipped ikut dihitung), `run_as` (human/service user), `organize` (pin/folder/tag).
- **AI triage** untuk event Slack/webhook/GitHub: tidak ditagih; bisa memfilter event yang tidak perlu action.
- **Riwayat run**: status `queued/running/completed/failed/skipped/cancelled`, `jam_id`, error.

### 1.2 Batas & temuan dari uji kita
- **Cloud machine tidak tersedia di plan org saat ini**: create automation dengan `machine_size: small` → `The small machine size is above this organization's plan`.
- **Binding ke device** hanya boleh dari **thread private** milik owner: `This thread ... is not private to open sukini`. Setelah thread di-`/private`, create automation dengan `thread: "this"` berhasil.
- **Run yang di-bind ke thread ini** tercatat `cancelled` dengan error `Run message was removed from the thread before it ran`; dua trigger lain `skipped` karena `Coalesced ... still waiting in the standing thread`. Eksekusi sempat memakai token (Particle-1 306.058 token/2 turn; deepseek ads 42,7 juta token/217 turn; total thread $0.00), tetapi status run bukan `completed`. Perlu diuji ulang saat thread idle/thread terpisah, atau dengan automation enabled + cap dinaikkan.
- **`max_runs_per_day` menghitung run cancelled/skipped**: setelah 4 run (2 cancelled + 2 skipped), run terjadwal 17:35Z `skipped` dengan `Over the max runs per day cap (4)`.
- **Model free-with-ads**: docs menyebut tidak bisa dipakai automation; namun run yang di-bind ke thread ini sempat memakai model thread (`deepseek/deepseek-v4.1-flash-1214-ads`) dan berjalan. Ini perlu diuji lebih lanjut; untuk automation `thread_mode: new`/cloud, aturan free-with-ads kemungkinan tetap berlaku.
- **Biaya**: automation tidak punya biaya fitur terpisah; run = model tokens + machine time. Di device: tanpa machine time; di cloud: machine minutes/credits. Model free-with-ads = $0; model berbayar = credits/BYOK. AI triage & judul thread tidak ditagih.

### 1.3 Rekomendasi
- Untuk uji berikutnya: naikkan `max_runs_per_day` (mis. 20), `enabled: true`, trigger `on_demand` + `schedule` satu kali saat thread idle; atau bind ke thread private terpisah yang tidak dipakai percakapan.
- Untuk loop produksi: automation `thread_mode: single` di thread private khusus loop (bukan thread percakapan), atau `thread_mode: new` dengan `dock`/cloud saat plan tersedia.
- Prompt automation harus **pendek** dan menunjuk ke protokol di repo (`docs/research/AUTONOMOUS_LOOP.md`), bukan menulis ulang seluruh instruksi.

---

## 2. Capy Captain — kapabilitas & batas

### 2.1 Yang bisa dilakukan
- **Long-lived agent** yang menjalankan **crew thread** (setiap crew thread = thread penuh dengan subagent sendiri).
- **Drive sendiri**: `AGENTS.md` (aturan Captain), `CREW.md` (aturan semua crew thread), `NOTES.md` (rencana/catatan), `skills/`, `reports/`, `renders/`, `handoffs/`.
- **Tracking**: pekerjaan dilacak sebagai issue; crew thread melapor ke Captain saat selesai atau butuh sesuatu; Captain hanya meneruskan yang butuh keputusan owner.
- **Goals & swarms**: `/goal` (metric/outcome), `/swarm` (metric hillclimb, batch sweep, multi-part build); budget/crew size/model diajukan ke **Needs you** dan tidak ada yang dibelanjakan sebelum disetujui.
- **Automation & API**: automation bisa membangunkan Captain; API bisa list/create Captain dan membaca crew.
- **Machine**: cloud (default) atau paired device; crew thread bisa diarahkan ke device yang sama atau device lain. Cloud Captain memakai machine time.
- **Sharing**: Everyone at org atau Only specific people; crew mengikuti akses Captain.

### 2.2 Batas
- Captain adalah **root thread terpisah**; bukan bagian dari thread ini. Ia bertindak sebagai owner, memakai GitHub access & koneksi model owner.
- Cloud Captain butuh cloud machine/credits; di org ini cloud machine belum tersedia, jadi Captain harus di **device** (laptop harus online) atau nanti di **dock/VPS**.
- Model free-with-ads: docs menyebut bisa dipakai di Captain/crew/subagent **saat Anda mengirim pesan dari app**; untuk run yang dimulai automation/tool, perlu diuji.
- Budget, crew size, dan model dibatasi oleh **Limits** Captain; hanya owner yang bisa menaikkan.

### 2.3 Rekomendasi
- Untuk Red Bean saat ini: **belum perlu Captain**. Satu thread + automation + Instabox MCP sudah cukup untuk loop RB1.
- Captain berguna nanti saat ada beberapa workstream paralel (RB1 v0.2, RB3 retrieval, benchmark v0.3) dan kita ingin seorang "research director" yang memecah tugas ke crew thread, melacak issue, dan melapor hanya yang butuh keputusan.
- Jika ingin mencoba Captain sekarang: buat Captain di **device** dengan model free-with-ads/Particle-1, purpose "direktur riset Red Bean; mulai dengan membaca progress dan mengusulkan pembagian tugas"; uji apakah greeting-nya jalan tanpa plan berbayar.

### 2.4 Uji Captain (2026-12-26)
- `captain.create` dengan model `deepseek/deepseek-v4.1-flash-1214-ads` **ditolak**: `Model rejected: DeepSeek V4.1 Flash 1214 (Free with ads) is free because it shows ads in the Capy web and desktop app, so it runs only in threads you message from there. ... pick another model such as Particle-1, which is free with no ads`.
- Dengan `particle/particle-1` (reasoning low), Captain `RB Director (test)` (`REDB-2`, `jam_01MAR8K7X175P561AV3YWVK8Q3`) **berhasil dibuat**: private, device `DESKTOP-1FS93EU`, project REDB, status idle, crew 0. Belum ada greeting di transcript; perlu dibuka/dikirim pesan untuk memulai.

---

## 3. Instabox — kapabilitas & batas

### 3.1 Free plan (angka dari docs)
| Item | Free |
|---|---|
| Machine | 1 |
| Running at once | 1 |
| Size | 4 vCPU / 8 GiB |
| Disk `/data` | 20 GiB fixed |
| Stored data cap | 200 GiB |
| Snapshots | 5 |
| Egress | 100 GiB/bulan |
| Members | 3 |
| Starts | 3/menit · 50/jam · 100/hari (hard limit) |
| Idle pause | 30 menit fixed |
| Max run | mulai 120 menit; tumbuh selama dipakai hingga 480 menit |
| Cooldown setelah max run | 5 menit + acak 0–15 menit |
| Template gratis | `agent-browser`, `android`, `omarchy`, `ci` |
| CI label gratis | `instabox-medium` saja |
| API keys aktif | 20 |
| `exec` bersamaan | 32 |
| Command timeout | 60 detik default, 600 detik max; background job tanpa batas waktu |
| Public ports | 16 per machine |
| Labels | 32 per machine |

Catatan:
- **Runtime free plan**: setiap run mulai 120 menit; 5 menit sebelum habis, service menghitung berapa menit mesin dipakai dalam 30 menit terakhir: ≥5 menit → +120 menit; 1–4 menit → +30 menit; 0 → berhenti. Maksimum 480 menit per run. Activity lease mencegah idle pause tetapi **tidak** memperpanjang max run.
- **Cooldown**: setelah pause karena max run, semua cara bangun (exec, SSH, file, public URL, wake, resume, start) ditolak `409 machine_cooldown` sampai cooldown selesai. Idle pause tidak punya cooldown. Ada aturan cooldown lebih panjang untuk pause max-run beruntun di free plan (lihat docs).
- **Batas jam bulanan**: docs menyebut error `credit_exhausted` bila "free machine used its hours for the month"; angka pastinya tidak tercantum di halaman yang saya baca — cek `instabox usage` / dashboard.
- **Tidak ada region pilihan**; platform yang menentukan host.
- **Free machine tidak ditagih** ($0.00); disk free termasuk; egress free 100 GiB/bulan.

### 3.2 Fitur utama
| Fitur | Kegunaan | Batas/catatan |
|---|---|---|
| **SSH** | `instabox ssh <machine>`; SSH token satu baris untuk terminal tanpa CLI; port forwarding; mosh | Token untuk terminal tanpa CLI; sesi lewat gateway; background SSH token tidak membangunkan mesin |
| **Snapshots** | Simpan software + `/data`; mulai mesin baru dari snapshot; fork; custom image; browse file snapshot | 5 snapshot di Free; memory/proses tidak ikut; snapshot dibagi ke org |
| **API keys** | `ibk_...`; `X-API-Key` atau `Authorization: Bearer`; scopes | Key tidak bisa manage key/Vault/GitHub CI/workspace/billing/session; 20 aktif |
| **Org Secrets** | Proxy: mesin melihat placeholder, proxy menukar nilai asli di header HTTPS ke host yang diizinkan; Direct: nilai asli masuk env/file | Proxy hanya HTTPS 443 & header; direct bisa dibaca kode di mesin (hati-hati); 64 direct refs; admin/owner untuk menyimpan |
| **Machine identity** | Token bertanda tangan ke service Anda; proxy menambahkan token short-lived ke request HTTPS ke host identity | Linux only; 8 host/8 metadata key; tidak ada credential di mesin |
| **Network policy** | Blokir outbound atau allowlist domain/range | Linux semua plan; per machine; bukan default workspace |
| **Webhooks** | POST bertanda tangan saat machine/snapshot berubah state | `whsec_...` sekali tampil; events: sandbox.created/started/stopped/suspended/error/deleted/queued/queue_ended, snapshot.created/failed/deleted, webhook.test; ada retry & delivery log |
| **CI** | GitHub Actions job di mesin Instabox fresh Ubuntu 24.04; `runs-on: instabox-medium` | Free hanya `instabox-medium`; tanpa GitHub Actions minutes; tiap job = start; plan limit & jam bulanan berlaku; perlu install Instabox GitHub App |
| **MCP** | Hosted server `https://api.instabox.sh/mcp`; tools: list/get/create machine, exec, read/write file, suspend/resume, save/list snapshot, delete, get_usage | Streamable HTTP; API key; scopes machines:read/write/delete, images:read/write; `exec` timeout ≤600s; read/write ≤1 MiB |
| **Ports** | URL HTTPS public/private untuk server di mesin | 16 public port; raw TCP preview (paid); private pakai token |
| **Run commands** | `instabox exec`, `instabox run --push`, background job, history 200 command, output 1 MiB | 60s default/600s max; background tanpa batas waktu; history 200 |
| **Lifecycle** | pause (memory+proses tetap), resume, stop (file tetap, memori hilang), start, reboot, delete | Operasi async; satu operasi per machine; machine yang di-pause manual tidak bangun otomatis |
| **Storage** | Mesin & snapshot disimpan sampai dihapus; deadline archive/delete 60–86400s; volume `/insta_volume` | Tidak ada region; stopped machine tidak dihapus otomatis |

### 3.3 Keamanan
- Jangan pernah menaruh API key di chat/repo. Untuk Capy MCP: simpan API key di form MCP (header `X-API-Key`), bukan di pesan.
- Gunakan **scoped key** untuk Capy MCP: `machines:read`, `machines:write`, `images:read`, `images:write`; tambah `machines:delete` hanya jika perlu.
- Untuk model provider/GitHub token di dalam mesin: gunakan **Org Secrets proxy** (nilai asli tidak masuk mesin) atau **Direct Secrets** hanya untuk yang benar-benar butuh env/file.
- Gunakan **network policy** untuk membatasi outbound mesin (mis. hanya github.com + api provider).
- Rotasi key jika pernah terekspos; key tidak bisa membuat key lain.

---

## 4. Integrasi Capy ↔ Instabox tanpa plan berbayar Capy

### 4.1 Opsi A — Instabox MCP di Capy (rekomendasi)
Capy mendukung remote MCP server Streamable HTTP dengan API key di header. Instabox menyediakan hosted MCP di `https://api.instabox.sh/mcp`.

Langkah:
1. Buat API key Instabox: dashboard → API keys → Create Key, atau `instabox keys create --name capy` (butuh CLI/login). Pilih scope: `machines:read`, `machines:write`, `images:read`, `images:write` (tambah `machines:delete` bila perlu).
2. Di Capy: **Settings → MCP & plugins → Add server → MCP server**.
   - URL: `https://api.instabox.sh/mcp`
   - Transport: Streamable HTTP
   - Authentication: API key
   - Header: `X-API-Key` = `<key>` (atau `Authorization` = `Bearer <key>`)
   - Owner: **Only you** (atau Organization untuk semua member)
   - Project: REDB (atau All projects)
   - Key: `instabox` (tool jadi `instabox__list_machines`, `instabox__exec`, dst.)
3. Test connection; lalu di thread ini kita bisa memanggil `instabox__list_machines`, `instabox__get_usage`, `instabox__create_machine`, `instabox__exec`, dst.

Catatan: Capy tidak perlu plan berbayar untuk MCP; yang dibutuhkan hanya API key Instabox. Ini bukan "Docker integration" Capy; ini MCP biasa.

### 4.2 Opsi B — CLI/API Instabox dari laptop
- Install CLI: `npm install -g instabox` atau `npx instabox@latest`; set `INSTABOX_API_KEY` di environment (jangan di repo).
- Perintah: `instabox create --name rb1 --template agent-browser`, `instabox exec rb1 -- bash scripts/verify.sh`, `instabox run --push . -- bash scripts/verify.sh`, `instabox snapshot save rb1 --name rb1-base`, `instabox suspend rb1`, `instabox resume rb1`, `instabox rm rb1`.
- Cocok untuk script lokal/cron; tetapi untuk automation Capy, MCP lebih langsung.

### 4.3 Opsi C — `capy dock` di mesin Instabox
- Instabox Linux VM bisa dipasang Dock CLI: `curl -fsSL https://downloads.capy.ai/stable/dock/install.sh | sh`, lalu `capy dock` (pairing pertama butuh terminal interaktif).
- Thread di mesin itu berjalan di `~/.capy/worktrees`, tanpa machine-time charge Capy.
- **Risiko**: free plan idle pause 30 menit dan max run 120→480 menit; dock akan offline saat pause/cooldown. Thread menunggu hingga 24 jam dan lanjut saat online. Untuk loop per chunk bisa; untuk selalu-online tidak ideal.
- Perlu diuji apakah `capy dock` di dalam Instabox tetap dianggap "in use" atau butuh activity lease/keepalive.

### 4.4 Opsi D — Instabox CI
- Install Instabox GitHub App di repo; ubah workflow `runs-on: instabox-medium` (Free hanya label ini).
- Tiap job dapat Ubuntu 24.04 fresh; tidak memakai GitHub Actions minutes; tiap job dihitung sebagai start; plan limit & jam bulanan berlaku.
- Cocok untuk `verify`/`report` job di `.github/workflows/autonomous-rb1.yml`; job `agent` tetap butuh `LLM_API_KEY` (aider) atau bisa diganti pemicu ke Capy automation.

### 4.5 Opsi E — Webhooks Instabox → Capy automation
- Buat automation Capy dengan trigger `incoming_webhook`; dapatkan URL webhook (rahasia).
- Daftarkan URL itu di Instabox webhooks (`instabox webhooks create <url> --event sandbox.started --event sandbox.suspended ...`).
- Instabox mengirim POST bertanda tangan (`whsec_...`); Capy memakai URL sebagai kredensial dan bisa memfilter dengan conditions/triage. Berguna untuk event-driven loop (mis. saat mesin selesai start, atau pause).

### 4.6 Perbandingan singkat
| Opsi | Capy paid plan? | Kapan cocok | Catatan |
|---|---|---|---|
| Instabox MCP | Tidak | Capy agent perlu create/exec/snapshot langsung | Paling bersih; butuh API key di MCP settings |
| CLI/API | Tidak | Script lokal/cron/CI | Butuh `INSTABOX_API_KEY` di env |
| `capy dock` di Instabox | Tidak | Thread Capy jalan di VPS | Free plan pause/cooldown; pairing butuh terminal |
| Instabox CI | Tidak | GitHub Actions verify/build | Free hanya `instabox-medium`; start & jam bulanan |
| Webhooks → Capy | Tidak | Event-driven automation | URL webhook = rahasia; verifikasi signature di sisi penerima |

---

## 5. Rancangan loop otonom Red Bean

### 5.1 Peran
- **Control plane**: Capy automation (thread private khusus loop) atau Captain (nanti, jika multi-workstream).
- **Execution plane**: Instabox machine dari snapshot `rb1-base` (repo + g++/cmake/node + data); Capy memanggil Instabox MCP `create_machine`/`exec`/`save_snapshot`/`suspend_machine`.
- **State/evidence**: GitHub repo (`tonhabits/red-bean-1`), CI, `docs/research/TEST_LEDGER.md`, `docs/research/RB_RESEARCH_PROGRESS.md`, `reports/`.
- **Protocol**: `docs/research/AUTONOMOUS_LOOP.md` (dibuat terpisah) — langkah baku setiap run.

### 5.2 Alur satu run
1. Baca `docs/research/RB_RESEARCH_PROGRESS.md` dan `PLAN_RB1.md`; pilih tugas teratas yang belum selesai.
2. Pastikan mesin Instabox ada (atau `create_machine` dari snapshot `rb1-base`); `exec` untuk `git pull`, build, `verify.sh`, benchmark.
3. Jika lulus: commit + push ke branch kerja; update ledger/progress; catat bukti (commit, CI, angka).
4. Rekomendasikan tugas berikutnya secara otomatis (tulis di ledger + pesan).
5. Jika gagal/butuh keputusan: simpan log, buka `request_decision`/`Needs you`, berhenti dengan laporan.
6. Hormati budget: `max_runs_per_day`, durasi mesin, cooldown, dan batas free plan.

### 5.3 Trigger & jadwal
- Mulai: `on_demand` untuk uji; setelah stabil: `schedule` (mis. tiap 60–180 menit) + `on_demand`.
- `thread_mode: single` di thread private khusus loop (bukan thread percakapan) agar konteks bertahan; atau `new` + `dock`/cloud bila tersedia.
- `max_runs_per_day`: mulai 4–8; naikkan setelah stabil.
- Model: mulai dengan model gratis (Particle-1 / free-with-ads bila diizinkan) atau BYOK; hindari model berbayar tanpa persetujuan.

### 5.4 Batas yang harus diingat
- Instabox free: 1 machine, 5 snapshot, 20 GiB disk, 100 GiB egress, idle pause 30 menit, max run 120→480 menit, cooldown 5–20 menit, start 3/menit · 50/jam · 100/hari, jam bulanan (cek usage).
- Capy automation: schedule floor 5 menit, `max_runs_per_day` menghitung cancelled/skipped, binding device butuh thread private, cloud machine butuh plan/credits.
- Jangan menaruh API key di chat/repo; gunakan MCP settings/Org Secrets.

---

## 6. Status & langkah berikutnya (2026-12-26)

- **Machine aktual**: `tesoci` (`m_agrjzzhx6v6tuja457tmbrrqri`), template `agent-browser`, 4 vCPU / 8 GiB / 20 GiB; repo di `/data/workspace/red-bean-1`; `cmake 3.31.6`, `g++ 14.2.0`, `node 22.23.5`.
- **MCP Instabox**: terhubung (12 tools: `listMachines`, `getMachine`, `createMachine`, `deleteMachine`, `exec`, `readFile`, `writeFile`, `suspendMachine`, `resumeMachine`, `saveSnapshot`, `listSnapshots`, `getUsage`).
- **Verifikasi**: `bash scripts/verify.sh` lulus di Instabox (build + ctest + semua tes penerimaan); snapshot `rb1-base` dibuat.
- **Workflow**: `instabox-control.yml` `status` sukses di GitHub Actions; `exec` memakai `--cwd /data/workspace/red-bean-1`.
- **Berikutnya**: T11 (parser RBN terpadu) dan T12 (skor popcount native + LUT6) selesai 2026-12-26 dan sudah di-merge ke `main` (PR #1, PR #2; `verify.sh` lulus di `tesoci`; lihat `reports/RBN_PARSER_V1.md`, `reports/POPCOUNT_LUT6_V1.md`); lanjut benchmark v0.3; uji workflow `exec` dan perbaiki automation (`max_runs_per_day`, thread private terpisah, error `Run message was removed from the thread before it ran`).
- **Opsional**: uji Captain di device dengan model gratis; uji `capy dock` di Instabox; uji Instabox CI `runs-on: instabox-medium`.

## 6b. Evaluasi usulan arsitektur 4 pilar (dari AI lain)

| Usulan | Penilaian | Koreksi / catatan |
|---|---|---|
| **Instabox MCP** untuk hemat egress & kontrol deterministik | **Setuju** | MCP mengirim teks/JSON, bukan streaming VNC; jauh lebih hemat dari 100 GiB egress/bulan. Tetap batasi output `exec` (1 MiB per stream) dan hindari desktop streaming. |
| **GitHub Actions cron `30 */7 * * *`** untuk pause/wake tiap 7 jam 30 menit | **Perlu dikoreksi** | (1) Cron `30 */7 * * *` bukan tiap 7,5 jam: `*/7` = jam 0,7,14,21 (gap 7,7,7,3). (2) Free plan max run **mulai 120 menit**, tumbuh sampai 480 menit; bukan 8 jam sejak awal. (3) Idle pause **30 menit fixed** dan tidak punya cooldown; cron 7,5 jam tidak mencegah idle pause. (4) Cooldown hanya setelah max run: 5 + acak 0–15 menit. (5) GitHub cron bisa delay. Lebih baik: biarkan idle-pause lalu wake on demand via MCP; untuk tugas panjang jaga aktivitas dan pantau max run; pause/resume mereset jendela run ke 120 menit. |
| **Rclone mount HF Dataset/Teldrive** untuk cold storage | **Belum perlu** | RB1/RB3 muat di 20 GiB; tambah hanya jika dataset >20 GiB. Mount menambah egress/latensi dan kompleksitas. |
| **Dashboard GitHub Pages + localStorage** | **Bisa, dengan catatan** | Capy API & GitHub API mengizinkan CORS (`access-control-allow-origin: *`), jadi dashboard bisa memanggil keduanya langsung. **Instabox API tidak mengirim CORS** (OPTIONS 404, GET tanpa `Access-Control-Allow-Origin`), jadi panggilan Instabox harus lewat proxy: GitHub Actions `instabox-control.yml` (secret `INSTABOX_API_KEY` di GitHub) atau Worker. localStorage bukan "tidak pernah bocor": XSS/ekstensi bisa membacanya; gunakan PAT fine-grained (Actions: read/write), CSP, tanpa skrip pihak ketiga, dan tombol hapus kunci. |
| **Oracle Always Free** | Dilewati sesuai permintaan | Fokus Instabox. |

## 7. Sumber
- Capy: `docs.capy.ai/automations`, `docs.capy.ai/captains`, `docs.capy.ai/integrations/mcp`, `docs.capy.ai/machines`, `docs.capy.ai/models-and-pricing`, `docs.capy.ai/async-work`, `docs.capy.ai/admin/security`.
- Instabox: `instabox.sh/docs/account/pricing`, `/account/limits`, `/machines/auto-pause`, `/machines/snapshots`, `/machines/lifecycle`, `/machines/run-commands`, `/machines/storage`, `/access/ssh`, `/access/ports`, `/security/api-keys`, `/security/secrets`, `/security/direct-secrets`, `/security/machine-identity`, `/security/network-policy`, `/integrations/webhooks`, `/integrations/mcp`, `/use-cases/ci`, `/use-cases/coding-agents`.

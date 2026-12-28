# Red Bean Control — Dashboard Statis (Capy × Instabox)

Dashboard statis satu file (`index.html`) untuk:
- melihat status thread Capy, 20 pesan terakhir, dan mengirim pesan / trigger automation;
- melihat workflow run GitHub Actions;
- mengontrol Instabox (status / wake / pause / resume / exec) lewat workflow `instabox-control.yml`.

## Model keamanan
- **Tidak ada backend.** Halaman ini hanya HTML/CSS/JS statis.
- **Capy API key** dan **GitHub fine-grained PAT** disimpan di `localStorage` browser Anda; tidak pernah ditulis ke repo.
- **Instabox API key tidak pernah masuk browser.** API Instabox tidak mengizinkan CORS dari browser, jadi dashboard memanggil GitHub Actions `instabox-control.yml`; workflow itu memakai secret `INSTABOX_API_KEY` di GitHub.
- Jangan pakai di komputer bersama. Klik **Hapus kunci** setelah selesai. localStorage bukan brankas: ekstensi browser/XSS bisa membacanya; gunakan PAT dengan izin minimal dan key Capy yang scoped.

## Setup sekali
1. **Secret Instabox**: repo GitHub → Settings → Secrets and variables → Actions → New repository secret:
   - Name: `INSTABOX_API_KEY`
   - Value: API key Instabox (`ibk_...`) dengan scope `machines:read`, `machines:write`, `images:read`, `images:write` (tambah `machines:delete` bila perlu).
2. **Commit & push** `dashboard/` dan `.github/workflows/instabox-control.yml` ke `main`.
3. **GitHub Pages**: repo → Settings → Pages → Source: **Deploy from a branch** → Branch: `main` → Folder: `/ (root)` → Save. URL: `https://tonhabits.github.io/red-bean-1/dashboard/`.
4. **Capy API key**: Capy → Settings → API → buat key (organization-scoped). Simpan untuk dashboard.
5. **GitHub PAT**: GitHub → Settings → Developer settings → Fine-grained tokens → Generate new token:
   - Repository access: `tonhabits/red-bean-1`
   - Permissions: **Actions: Read and write** (cukup untuk dispatch + baca run); Metadata: Read (otomatis).
6. Buka dashboard, isi Capy API key, thread ID (`jam_01MARCT4M9D01E6C1VG9XXJH3F` — REDB-3, default), automation ID (`automation_01MAQ2NR4487M2VRJS4J12BAYG`), GitHub PAT, repo, workflow, machine (`tesoci`); klik **Simpan**.
7. Uji: **Refresh semua** (Capy + GitHub), lalu **Status** di panel Instabox (dispatch workflow; butuh secret `INSTABOX_API_KEY`).

## Catatan
- `instabox-control.yml` memakai `instabox` CLI di runner GitHub; `exec` menjalankan shell string di machine Instabox.
- Workflow dispatch hanya bekerja jika file workflow ada di branch `main`.
- Capy API dan GitHub API mengizinkan CORS dari browser; Instabox API tidak, karena itu ada proxy workflow.
- Protokol loop dan setup operasional disimpan di Drive proyek (`project-red-bean-1/ops/`).

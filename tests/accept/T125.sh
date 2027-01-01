#!/usr/bin/env bash
# Tes penerimaan T125: version manager & launcher rb1-manager (install/use/switch/reinstall/remove, data aman).
set -uo pipefail

RB1="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT
fail=0
fail_msg() { echo "GAGAL T125: $*"; fail=1; }

MGR="scripts/rb1-manager.sh"
[[ -x "$MGR" ]] || { echo "GAGAL T125: $MGR tidak ada"; exit 1; }

# 1) Siapkan sumber rilis lokal: dua versi (0.81.0, 0.81.1) dari biner rb1 nyata.
SRC="$TMP/src"; mkdir -p "$SRC"
for ver in 0.81.0 0.81.1; do
  stage="$TMP/stage-$ver/rb1-v$ver-linux-x86_64"
  mkdir -p "$stage/data"
  cp "$RB1" "$stage/rb1"
  printf 'jumlahkan\n' > "$stage/data/aliases.txt"
  printf 'terbesar\n' > "$stage/data/synonyms.txt"
  tar -czf "$SRC/rb1-v$ver-linux-x86_64.tar.gz" -C "$TMP/stage-$ver" "rb1-v$ver-linux-x86_64"
  (cd "$SRC" && sha256sum "rb1-v$ver-linux-x86_64.tar.gz" > "rb1-v$ver-linux-x86_64.tar.gz.sha256")
  rm -rf "$TMP/stage-$ver"
done

export RB1_VM_HOME="$TMP/vm" RB1_VM_SOURCE="$SRC"
run_mgr() { bash "$MGR" "$@" 2>&1; }

# 2) Belum ada versi: current "(belum ada)", run gagal jelas.
out="$(run_mgr current)"; [[ "$out" == "(belum ada)" ]] || fail_msg "current awal salah: $out"
rc=0; run_mgr run -- --version >/dev/null 2>&1 || rc=$?
[[ $rc -ne 0 ]] || fail_msg "run tanpa versi aktif seharusnya gagal"

# 3) install 0.81.0 -> aktif otomatis, smoke --version berjalan.
out="$(run_mgr install 0.81.0)" || fail_msg "install 0.81.0 gagal: $out"
grep -q 'terpasang v0.81.0' <<<"$out" || fail_msg "pesan install 0.81.0 salah: $out"
[[ "$(run_mgr current)" == "0.81.0" ]] || fail_msg "current setelah install 0.81.0 bukan 0.81.0"
out="$(run_mgr run -- --version)" || fail_msg "run --version gagal"
grep -q 'Red Bean 1 v' <<<"$out" || fail_msg "keluaran run --version salah: $out"

# 4) Data pengguna ditulis; install 0.81.1 + use/switch 0.81.1 -> data utuh.
mkdir -p "$RB1_VM_HOME/data/models"
printf 'model-penting-123\n' > "$RB1_VM_HOME/data/models/penting.rbn"
printf 'catatan\n' > "$RB1_VM_HOME/data/notes.txt"
before="$(cat "$RB1_VM_HOME/data/models/penting.rbn")"
out="$(run_mgr install 0.81.1)" || fail_msg "install 0.81.1 gagal: $out"
[[ "$(run_mgr current)" == "0.81.0" ]] || fail_msg "install versi kedua tidak boleh mengubah versi aktif"
out="$(run_mgr use 0.81.1)" || fail_msg "use 0.81.1 gagal: $out"
[[ "$(run_mgr current)" == "0.81.1" ]] || fail_msg "current setelah use 0.81.1 salah"
[[ "$(cat "$RB1_VM_HOME/data/models/penting.rbn")" == "$before" ]] || fail_msg "data hilang setelah switch ke 0.81.1"
out="$(run_mgr switch 0.81.0)" || fail_msg "switch 0.81.0 gagal: $out"
[[ "$(run_mgr current)" == "0.81.0" ]] || fail_msg "current setelah switch 0.81.0 salah"
out="$(run_mgr list)"
grep -q '^\* 0\.81\.0' <<<"$out" || fail_msg "list tidak menandai 0.81.0 aktif: $out"
grep -q '^  0\.81\.1' <<<"$out" || fail_msg "list tidak memuat 0.81.1: $out"

# 5) reinstall versi aktif -> data tetap, biner tetap berjalan, current tetap.
out="$(run_mgr reinstall 0.81.0)" || fail_msg "reinstall 0.81.0 gagal: $out"
grep -q 'reinstall v0.81.0 selesai' <<<"$out" || fail_msg "pesan reinstall salah: $out"
[[ "$(run_mgr current)" == "0.81.0" ]] || fail_msg "current berubah setelah reinstall"
[[ -x "$RB1_VM_HOME/current/rb1" ]] || fail_msg "binary current hilang setelah reinstall"
[[ "$(cat "$RB1_VM_HOME/data/models/penting.rbn")" == "$before" ]] || fail_msg "data hilang setelah reinstall"
[[ -f "$RB1_VM_HOME/data/notes.txt" ]] || fail_msg "notes.txt hilang setelah reinstall"

# 6) remove versi aktif ditolak; remove versi non-aktif berhasil dan data aman.
rc=0; out="$(run_mgr remove 0.81.0)" || rc=$?
[[ $rc -ne 0 ]] || fail_msg "remove versi aktif seharusnya ditolak"
grep -q 'sedang aktif' <<<"$out" || fail_msg "pesan remove aktif salah: $out"
out="$(run_mgr remove 0.81.1)" || fail_msg "remove 0.81.1 gagal: $out"
[[ ! -d "$RB1_VM_HOME/versions/0.81.1" ]] || fail_msg "direktori 0.81.1 masih ada setelah remove"
[[ "$(cat "$RB1_VM_HOME/data/models/penting.rbn")" == "$before" ]] || fail_msg "data hilang setelah remove"
[[ -f "$RB1_VM_HOME/data/notes.txt" ]] || fail_msg "notes.txt hilang setelah remove"

# 7) install ulang versi yang sudah dihapus + checksum rusak ditolak.
out="$(run_mgr install 0.81.1)" || fail_msg "install ulang 0.81.1 gagal: $out"
cp "$SRC/rb1-v0.81.1-linux-x86_64.tar.gz" "$TMP/keep.tar.gz"
printf 'rusak' >> "$SRC/rb1-v0.81.1-linux-x86_64.tar.gz"
out="$(run_mgr reinstall 0.81.1)" && fail_msg "reinstall checksum rusak seharusnya gagal"
grep -q 'checksum SHA256 tidak cocok' <<<"$out" || fail_msg "pesan checksum salah: $out"
cp "$TMP/keep.tar.gz" "$SRC/rb1-v0.81.1-linux-x86_64.tar.gz"

# 8) install ganda ditolak; versi tidak valid ditolak.
rc=0; out="$(run_mgr install 0.81.0)" || rc=$?
[[ $rc -ne 0 ]] || fail_msg "install ganda seharusnya ditolak"
grep -q 'sudah terpasang' <<<"$out" || fail_msg "pesan install ganda salah: $out"
rc=0; out="$(run_mgr use 1.2)" || rc=$?
[[ $rc -ne 0 ]] || fail_msg "versi tidak valid seharusnya ditolak"

# 9) doctor: OK, versi aktif dan data terhitung; run selftest lewat versi aktif.
out="$(run_mgr doctor)" || fail_msg "doctor gagal: $out"
grep -q '^doctor=OK$' <<<"$out" || fail_msg "doctor bukan OK: $out"
grep -q '^versi_aktif=0.81.0$' <<<"$out" || fail_msg "doctor versi aktif salah: $out"
grep -q '^data_files=2$' <<<"$out" || fail_msg "doctor data_files salah: $out"
out="$(run_mgr run -- selftest)" || fail_msg "run selftest gagal"
grep -q 'SELFTEST PASS' <<<"$out" || fail_msg "selftest lewat manager tidak PASS: $out"
[[ "$(run_mgr path)" == "$RB1_VM_HOME/current/rb1" ]] || fail_msg "path salah"

# 10) layout rilis: launcher .desktop + ikon ada di repo dan disalin workflow rilis.
[[ -f packaging/rb1.desktop ]] || fail_msg "packaging/rb1.desktop tidak ada"
grep -q '^Exec=.*rb1-manager' packaging/rb1.desktop || fail_msg "Exec .desktop tidak memanggil rb1-manager"
grep -q '^Icon=rb1' packaging/rb1.desktop || fail_msg "Icon .desktop tidak diset"
[[ -f docs/assets/logo.png && -f docs/assets/logo.ico ]] || fail_msg "logo.png/logo.ico tidak ada"
grep -q 'rb1-manager.sh' .github/workflows/release-binaries.yml || fail_msg "workflow rilis tidak menyalin rb1-manager.sh"
grep -q 'packaging/rb1.desktop' .github/workflows/release-binaries.yml || fail_msg "workflow rilis tidak menyalin rb1.desktop"

if [[ $fail -eq 0 ]]; then echo "T125 OK"; else exit 1; fi

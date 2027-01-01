#!/usr/bin/env bash
# rb1-manager — version manager & launcher Red Bean 1 (Linux x86_64).
# Memasang, memilih, berpindah, dan memasang ulang versi rb1 dari GitHub Release
# (atau sumber lokal lewat RB1_VM_SOURCE) dengan verifikasi SHA256.
# Data pengguna (model .rbn, catatan) di $RB1_VM_HOME/data TIDAK pernah disentuh
# oleh use/switch/reinstall/remove.
#
# Pemakaian: rb1-manager.sh [--home DIR] <perintah> [argumen]
#   list | install <ver> | use <ver> | reinstall <ver> | remove <ver>
#   current | path | run -- <arg...> | doctor | remote
# Variabel lingkungan:
#   RB1_VM_HOME    root manager (default: ${XDG_DATA_HOME:-$HOME/.local/share}/rb1)
#   RB1_VM_SOURCE  direktori berisi arsip rilis lokal rb1-v<ver>-linux-x86_64.tar.gz + .sha256
#   RB1_VM_REPO    repo GitHub (default: tonhabits/red-bean-1)
set -euo pipefail

VM_HOME="${RB1_VM_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/rb1}"
REPO="${RB1_VM_REPO:-tonhabits/red-bean-1}"
PLATFORM="linux-x86_64"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --home) VM_HOME="$2"; shift 2 ;;
    --home=*) VM_HOME="${1#--home=}"; shift ;;
    -h|--help) sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) break ;;
  esac
done

VERSIONS="$VM_HOME/versions"
DATA="$VM_HOME/data"
MODELS="$DATA/models"
CURRENT="$VM_HOME/current"

die() { echo "rb1-manager: GAGAL: $*" >&2; exit 1; }
note() { echo "rb1-manager: $*"; }

valid_ver() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }

ensure_layout() {
  mkdir -p "$VERSIONS" "$MODELS"
  chmod 700 "$VM_HOME" "$DATA" 2>/dev/null || true
}

archive_name() { echo "rb1-v${1}-${PLATFORM}.tar.gz"; }

sha256_of() { sha256sum "$1" | awk '{print $1}'; }

fetch_release() {
  local ver="$1" dir="$2" name
  name="$(archive_name "$ver")"
  if [[ -n "${RB1_VM_SOURCE:-}" ]]; then
    [[ -f "$RB1_VM_SOURCE/$name" ]] || die "arsip lokal tidak ada: $RB1_VM_SOURCE/$name"
    cp "$RB1_VM_SOURCE/$name" "$dir/$name"
    if [[ -f "$RB1_VM_SOURCE/$name.sha256" ]]; then
      cp "$RB1_VM_SOURCE/$name.sha256" "$dir/$name.sha256"
    else
      (cd "$dir" && sha256sum "$name" > "$name.sha256")
    fi
    return 0
  fi
  command -v curl >/dev/null 2>&1 || die "curl tidak tersedia (set RB1_VM_SOURCE untuk arsip lokal)"
  local url="https://github.com/${REPO}/releases/download/v${ver}"
  curl -fsSL --retry 3 -o "$dir/$name" "$url/$name" || die "gagal mengunduh $url/$name"
  curl -fsSL --retry 3 -o "$dir/$name.sha256" "$url/$name.sha256" || die "gagal mengunduh $url/$name.sha256"
}

verify_archive() {
  local ver="$1" dir="$2" name expected actual
  name="$(archive_name "$ver")"
  [[ -f "$dir/$name" ]] || die "arsip tidak ditemukan: $name"
  [[ -f "$dir/$name.sha256" ]] || die "berkas .sha256 tidak ditemukan untuk $name"
  expected="$(awk '{print $1; exit}' "$dir/$name.sha256")"
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || die "format .sha256 tidak valid"
  actual="$(sha256_of "$dir/$name")"
  [[ "$expected" == "$actual" ]] || die "checksum SHA256 tidak cocok untuk $name (harap $expected, dapat $actual)"
  echo "$actual"
}

install_from_dir() {
  local ver="$1" dir="$2" stage="$VERSIONS/.stage-${ver}-$$"
  local name; name="$(archive_name "$ver")"
  rm -rf "$stage"; mkdir -p "$stage"
  tar -xzf "$dir/$name" -C "$stage" || { rm -rf "$stage"; die "gagal mengekstrak $name"; }
  local bin; bin="$(find "$stage" -maxdepth 3 -type f -name rb1 | head -n 1)"
  [[ -n "$bin" ]] || { rm -rf "$stage"; die "binary rb1 tidak ditemukan dalam arsip $name"; }
  chmod +x "$bin"
  local root; root="$(dirname "$bin")"
  local target="$VERSIONS/$ver"
  rm -rf "$target"
  mv "$root" "$target"
  rm -rf "$stage"
  # smoke: biner harus menjawab --version
  local out
  out="$("$target/rb1" --version 2>&1)" || die "smoke test gagal: $target/rb1 --version"
  [[ "$out" == *"Red Bean 1"* ]] || die "keluaran --version tidak dikenal: $out"
  {
    echo "version=$ver"
    echo "sha256=$(sha256_of "$dir/$name")"
    echo "installed_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "source=${RB1_VM_SOURCE:-https://github.com/${REPO}/releases/download/v${ver}}"
  } > "$target/manifest.txt"
}

cmd_install() {
  local ver="${1:-}"; valid_ver "$ver" || die "versi tidak valid (format X.Y.Z)"
  ensure_layout
  [[ -d "$VERSIONS/$ver" ]] && die "versi $ver sudah terpasang (pakai 'reinstall $ver' untuk memasang ulang)"
  local tmp; tmp="$(mktemp -d "${TMPDIR:-/tmp}/rb1-manager.XXXXXX")"
  trap 'rm -rf "$tmp"' RETURN
  fetch_release "$ver" "$tmp"
  local sha; sha="$(verify_archive "$ver" "$tmp")"
  install_from_dir "$ver" "$tmp"
  if [[ ! -L "$CURRENT" ]]; then ln -sfn "versions/$ver" "$CURRENT"; fi
  note "terpasang v$ver (sha256 $sha)"
}

cmd_use() {
  local ver="${1:-}"; valid_ver "$ver" || die "versi tidak valid (format X.Y.Z)"
  ensure_layout
  [[ -x "$VERSIONS/$ver/rb1" ]] || die "versi $ver belum terpasang (jalankan: install $ver)"
  ln -sfn "versions/$ver" "$CURRENT"
  note "versi aktif: v$ver"
}

cmd_reinstall() {
  local ver="${1:-}"; valid_ver "$ver" || die "versi tidak valid (format X.Y.Z)"
  ensure_layout
  local tmp; tmp="$(mktemp -d "${TMPDIR:-/tmp}/rb1-manager.XXXXXX")"
  trap 'rm -rf "$tmp"' RETURN
  fetch_release "$ver" "$tmp"
  verify_archive "$ver" "$tmp" >/dev/null
  local was_active=0
  [[ -L "$CURRENT" && "$(readlink "$CURRENT")" == "versions/$ver" ]] && was_active=1
  install_from_dir "$ver" "$tmp"
  if [[ "$was_active" == "1" ]]; then ln -sfn "versions/$ver" "$CURRENT"; fi
  note "reinstall v$ver selesai (data di $DATA aman)"
}

cmd_remove() {
  local ver="${1:-}"; valid_ver "$ver" || die "versi tidak valid (format X.Y.Z)"
  ensure_layout
  [[ -d "$VERSIONS/$ver" ]] || die "versi $ver tidak terpasang"
  if [[ -L "$CURRENT" && "$(readlink "$CURRENT")" == "versions/$ver" ]]; then
    die "v$ver sedang aktif — pindah dulu dengan 'use <versi-lain>'"
  fi
  rm -rf "$VERSIONS/$ver"
  note "v$ver dihapus (data di $DATA aman)"
}

cmd_current() {
  if [[ -L "$CURRENT" ]]; then readlink "$CURRENT" | sed 's|^versions/||'; else echo "(belum ada)"; fi
}

cmd_list() {
  ensure_layout
  local active; active="$(cmd_current)"
  if [[ -z "$(ls -A "$VERSIONS" 2>/dev/null)" ]]; then
    echo "(belum ada versi terpasang)"
  else
    for d in "$VERSIONS"/*/; do
      [[ -d "$d" ]] || continue
      local v; v="$(basename "$d")"
      local mark="  "; [[ "$v" == "$active" ]] && mark="* "
      local sha="-"; [[ -f "$d/manifest.txt" ]] && sha="$(awk -F= '/^sha256=/{print $2}' "$d/manifest.txt" | cut -c1-12)"
      echo "${mark}${v}  sha256:${sha}"
    done
  fi
}

cmd_remote() {
  command -v curl >/dev/null 2>&1 || die "curl tidak tersedia"
  curl -fsSL "https://api.github.com/repos/${REPO}/releases?per_page=30" \
    | python3 -c 'import json,sys; [print(r["tag_name"].lstrip("v")) for r in json.load(sys.stdin)]' 2>/dev/null \
    || die "gagal membaca daftar rilis dari GitHub"
}

cmd_run() {
  [[ "${1:-}" == "--" ]] && shift
  [[ -x "$CURRENT/rb1" ]] || die "belum ada versi aktif (install <ver> lalu use <ver>)"
  exec "$CURRENT/rb1" "$@"
}

cmd_doctor() {
  local ok=0
  echo "home=$VM_HOME"
  echo "versi_aktif=$(cmd_current)"
  local count; count="$(find "$VERSIONS" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)"
  echo "versi_terpasang=$count"
  local dfiles; dfiles="$(find "$DATA" -type f 2>/dev/null | wc -l)"
  echo "data_files=$dfiles"
  echo "data_checksum=$(find "$DATA" -type f -print0 2>/dev/null | sort -z | xargs -0 -r sha256sum | sha256sum | awk '{print $1}')"
  if [[ -L "$CURRENT" && -x "$CURRENT/rb1" ]]; then
    echo "current_binary=OK"
  else
    echo "current_binary=TIDAK_ADA"; ok=1
  fi
  [[ -d "$DATA" ]] || ok=1
  echo "doctor=$([[ $ok == 0 ]] && echo OK || echo GAGAL)"
  return $ok
}

cmd="${1:-}"; shift || true
case "$cmd" in
  install) cmd_install "$@" ;;
  use|switch) cmd_use "$@" ;;
  reinstall) cmd_reinstall "$@" ;;
  remove) cmd_remove "$@" ;;
  current) cmd_current ;;
  list|ls) cmd_list ;;
  remote) cmd_remote ;;
  run) cmd_run "$@" ;;
  path) echo "$CURRENT/rb1" ;;
  doctor) cmd_doctor ;;
  "") sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  *) die "perintah tidak dikenal: $cmd (lihat --help)" ;;
esac

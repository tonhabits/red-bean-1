"""Local Trusted Core (LTC) v0 — deterministic data-plane core (Python stdlib only).

Pure functions: classify, redact, hash, policy check, plus append-only hash-chained audit.
No network, no model, no GPU, no third-party dependencies.
"""

import hashlib
import hmac
import json
import os
import re
import secrets
import threading
import time

VERSION = "0.2.1"
SERVICE_NAME = "ltc"
DEFAULT_LISTEN = "127.0.0.1:8795"


def ltc_home():
    return os.environ.get("LTC_HOME") or os.path.join(os.path.expanduser("~"), ".capy", "ltc")


def data_dir():
    return os.path.join(ltc_home(), "data")


def audit_dir():
    return os.path.join(data_dir(), "audit")


def audit_log_path():
    return os.path.join(audit_dir(), "audit.log")


def token_path():
    return os.path.join(data_dir(), "token")


# ---------------------------------------------------------------------------
# Redaction patterns (deterministic regexes; order matters)
# Each entry: (name, compiled regex, category)
# ---------------------------------------------------------------------------

_PATTERN_SPECS = [
    ("private_key_block", r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z0-9 ]*PRIVATE KEY-----", "credential"),
    ("env_secret_line", r"(?m)^[ \t]*(?:export[ \t]+)?[A-Z0-9_]*(?:KEY|TOKEN|SECRET|PASSWORD|PASSWD|PWD|CREDENTIAL)[A-Z0-9_]*[ \t]*=[ \t]*\S[^\n]*$", "credential"),
    ("aws_access_key", r"\b(?:AKIA|ASIA|ABIA|ACCA)[0-9A-Z]{16}\b", "credential"),
    ("aws_secret_key", r"(?i)\baws[_ -]?(?:secret[_ -]?)?(?:access[_ -]?)?key\b[ \t]*[:=][ \t]*[\"']?[A-Za-z0-9/+=]{40}[\"']?", "credential"),
    ("github_token", r"\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b", "credential"),
    ("gitlab_token", r"\bglpat-[A-Za-z0-9_-]{16,}\b", "credential"),
    ("slack_token", r"\bxox[baprs]-[A-Za-z0-9-]{10,}\b", "credential"),
    ("npm_token", r"\bnpm_[A-Za-z0-9]{20,}\b", "credential"),
    ("stripe_key", r"\b(?:sk|pk|rk)_(?:live|test)_[A-Za-z0-9]{16,}\b", "credential"),
    ("openai_key", r"\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{20,}\b", "credential"),
    ("google_api_key", r"\bAIza[0-9A-Za-z_-]{35}\b", "credential"),
    ("telegram_bot_token", r"\b\d{8,10}:[A-Za-z0-9_-]{35}\b", "credential"),
    ("jwt", r"\beyJ[A-Za-z0-9_-]{8,}\.eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\b", "credential"),
    ("bearer_token", r"(?i)\bBearer[ \t]+[A-Za-z0-9._~+/=-]{12,}", "credential"),
    ("basic_auth", r"(?i)\bBasic[ \t]+[A-Za-z0-9+/=]{12,}", "credential"),
    ("url_credentials", r"\b[a-z][a-z0-9+.-]*://[^\s/:@]+:[^\s/@]+@[^\s]+", "credential"),
    ("password_assignment", r"(?i)\b(?:password|passwd|pwd|passcode|sandi|kata[ \t]+sandi)\b[ \t]*(?:[:=]|adalah|is)[ \t]*[\"']?[^\s\"']{3,}[\"']?", "credential"),
    ("api_key_assignment", r"(?i)\b(?:api[ _-]?key|api[ _-]?secret|access[ _-]?token|auth[ _-]?token|secret[ _-]?key|client[ _-]?secret|private[ _-]?key|kunci[ \t]+api|token)\b[ \t]*[:=][ \t]*[\"']?[A-Za-z0-9._~+/=-]{8,}[\"']?", "credential"),
    ("cookie_header", r"(?im)^[ \t]*(?:set-)?cookie[ \t]*:[ \t]*[^\n]+$", "credential"),
    ("otp_code", r"(?i)\b(?:otp|kode[ \t]+verifikasi|kode[ \t]+otp|verification[ \t]+code)\b[^0-9\n]{0,15}\d{4,8}\b", "credential"),
    ("email", r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b", "personal"),
    ("phone_id", r"(?<![0-9A-Za-z])(?:\+62|62|0)[ -]?8(?:[ -]?\d){7,11}(?![0-9A-Za-z])", "personal"),
    ("phone_intl", r"(?<![\w+])\+\d{1,3}[ -](?:\(?\d{1,4}\)?[ -]?){2,4}\d{2,4}\b", "personal"),
    ("nik_context", r"(?i)\b(?:nik|no\.?[ \t]*ktp|nomor[ \t]+ktp|ktp)\b[ \t]*[:=.#]?[ \t]*\d{16}\b", "personal"),
    ("credit_card", r"(?i)\b(?:kartu[ \t]+kredit|credit[ \t]+card|visa|mastercard)\b[^0-9\n]{0,12}(?:\d[ -]?){12,18}\d\b", "personal"),
    ("nik_grouped", r"(?<!\d)\d{4}[ -]\d{4}[ -]\d{4}[ -]\d{4}(?!\d)", "personal"),
    ("nik_bare16", r"(?<![0-9A-Za-z])(?:1[1-9]|2[1-9]|3[1-9]|4[1-9]|5[1-9]|6[1-9]|7[1-9]|8[1-9]|9[1-4])\d{14}(?![0-9A-Za-z])", "personal"),
    ("npwp", r"(?<!\d)\d{2}\.\d{3}\.\d{3}\.\d-\d{3}\.\d{3}(?!\d)", "personal"),
    ("npwp_context", r"(?i)\bnpwp\b[ \t]*[:=.#]?[ \t]*\d{15,16}\b", "personal"),
    ("bank_account", r"(?i)\b(?:no\.?[ \t]*)?(?:rekening|rek|norek|account[ \t]*(?:number|no\.?)?)\b[ \t]*[:=#.]?[ \t]*\d[\d -]{6,18}\d", "personal"),
    ("passport", r"(?i)\b(?:paspor|passport)\b[ \t]*(?:no\.?|number)?[ \t]*[:=#.]?[ \t]*[A-Z]{1,2}\d{6,8}\b", "personal"),
    ("address_street", r"(?i)\b(?:jl\.?|jalan|gg\.?|gang|perum(?:ahan)?|kompleks?)[ \t]+[A-Za-z0-9][^\n,;]{2,70}", "personal"),
    ("address_block", r"(?i)\b(?:blok|blk\.?)[ \t]+[A-Z]?[0-9]{1,3}[A-Za-z]?\b", "personal"),
    ("address_rt_rw", r"(?i)\b(?:rt|rw)[ \t]*\.?[ \t]*\d{1,3}[ \t]*/[ \t]*(?:rt|rw)?[ \t]*\.?[ \t]*\d{1,3}\b", "personal"),
    ("address_admin", r"(?i)\b(?:kel\.?|kelurahan|kec\.?|kecamatan|kab\.?|kabupaten|kota)[ \t]+[A-Za-z][A-Za-z .'-]{2,40}", "personal"),
    ("date_of_birth", r"(?i)\b(?:tanggal[ \t]+lahir|tgl[ \t]+lahir|lahir|ttl|tempat[ \t]+lahir|date[ \t]+of[ \t]+birth|dob|birth[ \t]*date)\b[^0-9\n]{0,15}(?:\d{1,2}[-/ ]\d{1,2}[-/ ]\d{2,4}|\d{4}[-/]\d{1,2}[-/]\d{1,2})\b", "personal"),
    ("letter_body", r"(?is)(?:^|\n)[ \t]*(?:dengan[ \t]+hormat|yth\.?[ \t]|kepada[ \t]+yth\.?|dear[ \t]+[A-Za-z]|assalamu.?alaikum)[\s\S]*?(?:(?:^|\n)[ \t]*(?:hormat[ \t]+kami|terima[ \t]+kasih|wassalamu.?alaikum|sincerely|best[ \t]+regards|kind[ \t]+regards|regards)[\s\S]*|\Z)", "content"),
]

PATTERNS = [(name, re.compile(rx), cat) for name, rx, cat in _PATTERN_SPECS]
PATTERN_NAMES = [name for name, _, _ in PATTERNS]
CATEGORY_BY_PATTERN = {name: cat for name, _, cat in PATTERNS}
assert len(PATTERN_NAMES) == len(set(PATTERN_NAMES)), "duplicate pattern names"


def redact(text):
    """Return (redacted_text, counts_by_pattern). Deterministic and idempotent."""
    if not isinstance(text, str):
        raise TypeError("text must be str")
    out = text
    counts = {}
    for name, rx, _cat in PATTERNS:
        placeholder = "[REDACTED:%s]" % name.upper()
        out, n = rx.subn(placeholder, out)
        if n:
            counts[name] = counts.get(name, 0) + n
    return out, counts


# ---------------------------------------------------------------------------
# Classification K1 / K2 / K3
# ---------------------------------------------------------------------------

K3_KEYWORDS = [
    "rahasia", "confidential", "terbatas", "internal only", "jangan dibagikan",
    "do not share", "kontrak", "perjanjian", "nda", "embargo", "belum publik",
    "rahasia dagang", "trade secret", "data pribadi", "data pelanggan",
    "kredensial", "password", "passwd", "kata sandi", "api key", "kunci api",
    "private key", "secret key", "isi surat", "isi email", "ktp", "nik",
    "npwp", "paspor", "rekening", "kartu kredit", "gaji", "payroll", "pajak",
    "laporan keuangan", "surat resmi", "dokumen hukum", "kode otp",
    "proprietary", "rahasia dagang", "source code proprietary",
]

K2_KEYWORDS = [
    "rencana", "plan", "koordinasi", "coordination", "catatan", "notes",
    "memo", "internal", "roadmap", "todo", "handoff", "draft", "rancangan",
    "jadwal", "log", "laporan", "report", "strategi", "arsitektur", "rapat",
    "meeting", "review", "target", "sprint", "backlog",
]

K1_KEYWORDS = [
    "public", "publik", "open source", "open-source", "readme", "license",
    "lisensi", "github.com/tonhabits", "pull request", "issue", "changelog",
    "dokumentasi", "tutorial", "contoh kode", "release notes", "docs",
    "repository publik", "repo publik",
]


def _kw_regex(keywords):
    return re.compile(r"(?i)(?<![A-Za-z0-9_])(?:" + "|".join(re.escape(k) for k in keywords) + r")(?![A-Za-z0-9_])")


_K3_RX = _kw_regex(K3_KEYWORDS)
_K2_RX = _kw_regex(K2_KEYWORDS)
_K1_RX = _kw_regex(K1_KEYWORDS)


def classify(text):
    """Return {class, reasons, sha256, length}. Conservative: unknown defaults to K2."""
    if not isinstance(text, str):
        raise TypeError("text must be str")
    _redacted, counts = redact(text)
    reasons = []
    if counts:
        for name in counts:
            reasons.append("pattern:" + name)
        return {"class": "K3", "reasons": reasons[:16], "sha256": sha256_hex(text), "length": len(text)}

    k3_hits = sorted(set(m.group(0).lower() for m in _K3_RX.finditer(text)))
    if k3_hits:
        return {"class": "K3", "reasons": ["keyword:" + k for k in k3_hits[:16]], "sha256": sha256_hex(text), "length": len(text)}

    k2_hits = sorted(set(m.group(0).lower() for m in _K2_RX.finditer(text)))
    if k2_hits:
        return {"class": "K2", "reasons": ["keyword:" + k for k in k2_hits[:16]], "sha256": sha256_hex(text), "length": len(text)}

    k1_hits = sorted(set(m.group(0).lower() for m in _K1_RX.finditer(text)))
    if k1_hits:
        return {"class": "K1", "reasons": ["keyword:" + k for k in k1_hits[:16]], "sha256": sha256_hex(text), "length": len(text)}

    return {"class": "K2", "reasons": ["default_fail_closed"], "sha256": sha256_hex(text), "length": len(text)}


# ---------------------------------------------------------------------------
# Hash
# ---------------------------------------------------------------------------

def sha256_hex(text):
    if not isinstance(text, str):
        raise TypeError("text must be str")
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


# ---------------------------------------------------------------------------
# Policy check (zone routing)
# ---------------------------------------------------------------------------

ZONE_ALIASES = {
    "a": "A", "zona-a": "A", "zona_a": "A", "local": "A", "ltc": "A",
    "b": "B", "zona-b": "B", "zona_b": "B", "capy-ads": "B", "capy_ads": "B", "capy": "B",
    "c": "C", "zona-c": "C", "zona_c": "C", "zdr": "C", "paid-zdr": "C",
    "freepi": "FREEPI", "freepi-cli": "FREEPI",
}

CLASS_ALIASES = {"k1": "K1", "k2": "K2", "k3": "K3"}


def normalize_zone(zone):
    if not isinstance(zone, str):
        raise ValueError("zone must be str")
    key = zone.strip().lower()
    if key in ZONE_ALIASES:
        return ZONE_ALIASES[key]
    raise ValueError("unknown zone: %r (allowed: A, B, C, freepi)" % zone)


def normalize_class(cls):
    if not isinstance(cls, str):
        raise ValueError("class must be str")
    key = cls.strip().lower()
    if key in CLASS_ALIASES:
        return CLASS_ALIASES[key]
    raise ValueError("unknown class: %r (allowed: K1, K2, K3)" % cls)


PROFILE_ALIASES = {
    "red-bean": "red-bean", "redbean": "red-bean", "red_bean": "red-bean",
    "red-bean-cluster": "red-bean", "redbean-cluster": "red-bean",
}


def normalize_profile(profile):
    if profile is None or profile == "":
        return None
    if not isinstance(profile, str):
        raise ValueError("profile must be str")
    key = profile.strip().lower()
    if key in PROFILE_ALIASES:
        return PROFILE_ALIASES[key]
    raise ValueError("unknown profile: %r (allowed: red-bean)" % profile)


def policy_check(cls, zone, derivative=False, profile=None):
    """Decide whether payload of class `cls` may be sent to `zone`.

    derivative=True means payload is only a derived artifact (redacted text, label, hash,
    aggregate) — K3 derivatives may go to Zone B; K2/K3 never go to freepi.
    profile="red-bean": klaster red-bean proprietary — freepi dilarang permanen untuk SEMUA
    kelas (termasuk K1), arahan owner 30 Des 2026.
    """
    c = normalize_class(cls)
    z = normalize_zone(zone)
    deriv = bool(derivative)
    prof = normalize_profile(profile)

    if prof == "red-bean" and z == "FREEPI":
        return {"allowed": False, "class": c, "zone": z, "derivative": deriv, "profile": prof,
                "code": "REDBEAN_FREEPI_FORBIDDEN",
                "reason": "Freepi dilarang permanen untuk klaster red-bean (semua kelas, arahan owner 30 Des 2026)."}

    if z == "A":
        return {"allowed": True, "class": c, "zone": z, "derivative": deriv, "profile": prof,
                "code": "LOCAL_ALWAYS_ALLOWED",
                "reason": "Zona A (Local Trusted Core) memproses semua kelas K1-K3."}

    if z == "FREEPI":
        if c == "K1":
            return {"allowed": True, "class": c, "zone": z, "derivative": deriv, "profile": prof,
                    "code": "K1_PUBLIC_ONLY", "reason": "K1 publik boleh ke freepi; K2/K3 tidak pernah."}
        return {"allowed": False, "class": c, "zone": z, "derivative": deriv, "profile": prof,
                "code": "FREEPI_K2_K3_FORBIDDEN",
                "reason": "Freepi dilarang untuk K2/K3 (standar LTC aturan 4)."}

    if z == "B":
        if c in ("K1", "K2"):
            return {"allowed": True, "class": c, "zone": z, "derivative": deriv, "profile": prof,
                    "code": "ZONE_B_%s_ALLOWED" % c,
                    "reason": "Zona B (Capy free-with-ads) boleh untuk K1/K2."}
        if deriv:
            return {"allowed": True, "class": c, "zone": z, "derivative": True, "profile": prof,
                    "code": "K3_DERIVATIVE_ONLY",
                    "reason": "K3 hanya boleh keluar Zona A sebagai turunan teredaksi/label/hash."}
        return {"allowed": False, "class": c, "zone": z, "derivative": False, "profile": prof,
                "code": "K3_ONLY_ZONE_A",
                "reason": "K3 sensitif hanya boleh diproses di Zona A; bukan payload mentah ke Zona B."}

    # z == "C" (paid ZDR route, reserved)
    return {"allowed": True, "class": c, "zone": z, "derivative": deriv, "profile": prof,
            "code": "ZONE_C_ZDR_%s" % c,
            "reason": "Zona C (ZDR berbayar, dicadangkan) boleh semua kelas; belum diaktifkan."}


# ---------------------------------------------------------------------------
# Append-only, hash-chained audit log
# ---------------------------------------------------------------------------

GENESIS_HASH = "0" * 64


def _canonical(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def compute_entry_hash(entry_without_hash):
    return hashlib.sha256(_canonical(entry_without_hash).encode("utf-8")).hexdigest()


class AuditLog:
    """Append-only JSONL audit log with sha256 hash chain. Never stores raw payload."""

    def __init__(self, path=None, fsync=True):
        self.path = path or audit_log_path()
        self.fsync = fsync
        self._lock = threading.Lock()
        self._seq = 0
        self._last_hash = GENESIS_HASH
        self._load_tail()

    def _ensure_dirs(self):
        d = os.path.dirname(self.path)
        os.makedirs(d, mode=0o700, exist_ok=True)
        try:
            os.chmod(d, 0o700)
        except OSError:
            pass

    def _load_tail(self):
        if not os.path.exists(self.path):
            return
        last = None
        with open(self.path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    obj = json.loads(line)
                except ValueError:
                    continue
                if isinstance(obj, dict) and "seq" in obj and "entry_hash" in obj:
                    last = obj
        if last is not None:
            self._seq = int(last["seq"])
            self._last_hash = str(last["entry_hash"])

    def append(self, action, result, cls=None, input_sha256=None, input_len=None):
        with self._lock:
            self._ensure_dirs()
            entry = {
                "seq": self._seq + 1,
                "ts": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
                "ts_unix": round(time.time(), 3),
                "service": SERVICE_NAME,
                "version": VERSION,
                "action": action,
                "class": cls,
                "input_sha256": input_sha256,
                "input_len": input_len,
                "result": result,
                "prev_hash": self._last_hash,
            }
            entry["entry_hash"] = compute_entry_hash(entry)
            line = _canonical(entry) + "\n"
            fd = os.open(self.path, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)
            try:
                os.write(fd, line.encode("utf-8"))
                if self.fsync:
                    os.fsync(fd)
            finally:
                os.close(fd)
            try:
                os.chmod(self.path, 0o600)
            except OSError:
                pass
            self._seq = entry["seq"]
            self._last_hash = entry["entry_hash"]
            return entry

    def tail(self, limit=20):
        limit = max(1, min(int(limit), 500))
        if not os.path.exists(self.path):
            return []
        lines = []
        with open(self.path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line:
                    lines.append(line)
        out = []
        for line in lines[-limit:]:
            try:
                out.append(json.loads(line))
            except ValueError:
                out.append({"corrupt": True})
        return out

    def count(self):
        return self._seq

    def verify(self):
        """Verify hash chain of the whole log. Returns {ok, entries, broken_at}."""
        if not os.path.exists(self.path):
            return {"ok": True, "entries": 0, "broken_at": None}
        prev = GENESIS_HASH
        seq_expected = 1
        n = 0
        with open(self.path, "r", encoding="utf-8") as f:
            for lineno, line in enumerate(f, 1):
                line = line.strip()
                if not line:
                    continue
                try:
                    obj = json.loads(line)
                except ValueError:
                    return {"ok": False, "entries": n, "broken_at": lineno, "reason": "invalid_json"}
                if not isinstance(obj, dict) or "entry_hash" not in obj:
                    return {"ok": False, "entries": n, "broken_at": lineno, "reason": "missing_entry_hash"}
                stored = obj.get("entry_hash")
                body = {k: v for k, v in obj.items() if k != "entry_hash"}
                if obj.get("prev_hash") != prev:
                    return {"ok": False, "entries": n, "broken_at": obj.get("seq", lineno), "reason": "prev_hash_mismatch"}
                if obj.get("seq") != seq_expected:
                    return {"ok": False, "entries": n, "broken_at": obj.get("seq", lineno), "reason": "seq_gap"}
                if compute_entry_hash(body) != stored:
                    return {"ok": False, "entries": n, "broken_at": obj.get("seq", lineno), "reason": "entry_hash_mismatch"}
                prev = stored
                seq_expected += 1
                n += 1
        return {"ok": True, "entries": n, "broken_at": None}


# ---------------------------------------------------------------------------
# Token helpers
# ---------------------------------------------------------------------------

def load_token(path=None):
    p = path or token_path()
    if not os.path.exists(p):
        raise FileNotFoundError("token file missing: %s" % p)
    mode = os.stat(p).st_mode & 0o777
    if mode & 0o077:
        raise PermissionError("token file %s has unsafe mode %04o (must be 0600)" % (p, mode))
    with open(p, "r", encoding="utf-8") as f:
        tok = f.read().strip()
    if len(tok) < 32:
        raise ValueError("token too short")
    return tok


def token_matches(provided, expected):
    if not provided or not expected:
        return False
    return hmac.compare_digest(str(provided), str(expected))


def generate_token():
    return secrets.token_hex(32)


def write_token_atomic(token, path=None):
    """Atomically replace the token file with mode 0600 (temp file + os.replace)."""
    if not isinstance(token, str) or len(token.strip()) < 32:
        raise ValueError("token must be at least 32 chars")
    p = path or token_path()
    d = os.path.dirname(p)
    os.makedirs(d, mode=0o700, exist_ok=True)
    try:
        os.chmod(d, 0o700)
    except OSError:
        pass
    tmp = "%s.tmp.%d" % (p, os.getpid())
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    try:
        os.write(fd, (token.strip() + "\n").encode("utf-8"))
        os.fsync(fd)
    finally:
        os.close(fd)
    os.chmod(tmp, 0o600)
    os.replace(tmp, p)
    os.chmod(p, 0o600)
    return p


def check_secret_perms():
    """Return list of (path, actual_mode, expected_mode, ok) for data dir and secret files."""
    checks = []
    for p, exp in ((ltc_home(), 0o700), (data_dir(), 0o700), (audit_dir(), 0o700), (token_path(), 0o600), (audit_log_path(), 0o600)):
        if os.path.exists(p):
            mode = os.stat(p).st_mode & 0o777
            checks.append({"path": p, "mode": "%04o" % mode, "expected": "%04o" % exp, "ok": (mode & 0o777) == exp})
        else:
            checks.append({"path": p, "mode": None, "expected": "%04o" % exp, "ok": False})
    return checks


# ---------------------------------------------------------------------------
# Combined process helper
# ---------------------------------------------------------------------------

def process_payload(text, zone=None, profile=None):
    cls = classify(text)
    red, counts = redact(text)
    res = {
        "class": cls["class"],
        "reasons": cls["reasons"],
        "redacted": red,
        "counts": counts,
        "total_redactions": sum(counts.values()),
        "sha256_in": cls["sha256"],
        "sha256_out": sha256_hex(red),
        "length_in": len(text),
        "length_out": len(red),
    }
    if zone is not None:
        res["policy"] = policy_check(cls["class"], zone, derivative=True, profile=profile)
    return res

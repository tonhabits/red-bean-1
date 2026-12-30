"""Local Trusted Core (LTC) v0.2 — small stdlib client library.

Usage:
    import ltc_client
    print(ltc_client.classify("README repo publik ..."))
    print(ltc_client.process("Hubungi budi@example.com", zone="B"))

Token dibaca dari env LTC_TOKEN atau file 0600 `~/.capy/ltc/data/token`
(atau `$LTC_HOME/data/token`), divalidasi izinnya sebelum dipakai.
"""

import json
import os
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ltc_core as core  # noqa: E402

DEFAULT_URL = "http://" + core.DEFAULT_LISTEN


class LTCError(RuntimeError):
    """Error dari service LTC (HTTP non-2xx atau kegagalan koneksi)."""

    def __init__(self, message, status=None, code=None, payload=None):
        super().__init__(message)
        self.status = status
        self.code = code
        self.payload = payload


def _read_token(token=None):
    if token:
        return token
    env = os.environ.get("LTC_TOKEN")
    if env:
        return env.strip()
    return core.load_token()


class LTCClient:
    def __init__(self, base_url=None, token=None, timeout=10):
        self.base_url = (base_url or os.environ.get("LTC_URL") or DEFAULT_URL).rstrip("/")
        self._token = token
        self.timeout = timeout

    def _auth_token(self):
        return _read_token(self._token)

    def _request(self, method, path, payload=None, auth=True):
        url = self.base_url + path
        data = None
        headers = {"Accept": "application/json"}
        if payload is not None:
            data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
            headers["Content-Type"] = "application/json"
        if auth:
            headers["Authorization"] = "Bearer " + self._auth_token()
        req = urllib.request.Request(url, data=data, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as exc:
            raw = exc.read().decode("utf-8", "replace")
            try:
                body = json.loads(raw)
            except ValueError:
                body = {"error": "http_%d" % exc.code, "message": raw[:300]}
            raise LTCError("HTTP %d: %s" % (exc.code, body.get("error", "error")), status=exc.code,
                           code=body.get("error"), payload=body)
        except urllib.error.URLError as exc:
            raise LTCError("cannot reach ltc at %s: %s" % (url, exc.reason), code="connection_failed")

    def health(self):
        return self._request("GET", "/healthz", auth=False)

    def classify(self, text):
        return self._request("POST", "/v1/classify", {"text": text})

    def redact(self, text):
        return self._request("POST", "/v1/redact", {"text": text})

    def hash_text(self, text):
        return self._request("POST", "/v1/hash", {"text": text})

    def policy_check(self, cls, zone, derivative=False, profile=None):
        payload = {"class": cls, "zone": zone, "derivative": bool(derivative)}
        if profile is not None:
            payload["profile"] = profile
        return self._request("POST", "/v1/policy/check", payload)

    def process(self, text, zone=None, profile=None):
        payload = {"text": text}
        if zone is not None:
            payload["zone"] = zone
        if profile is not None:
            payload["profile"] = profile
        return self._request("POST", "/v1/process", payload)

    def audit_tail(self, limit=20):
        return self._request("GET", "/v1/audit?limit=%d" % int(limit))

    def audit_verify(self):
        return self._request("GET", "/v1/audit/verify")

    def selfcheck_egress(self):
        return self._request("GET", "/v1/selfcheck/egress")


# Convenience module-level functions (new client per call so token rotation is picked up).
def classify(text, **kw):
    return LTCClient(**kw).classify(text)


def redact(text, **kw):
    return LTCClient(**kw).redact(text)


def process(text, zone=None, profile=None, **kw):
    return LTCClient(**kw).process(text, zone=zone, profile=profile)


def policy_check(cls, zone, derivative=False, profile=None, **kw):
    return LTCClient(**kw).policy_check(cls, zone, derivative=derivative, profile=profile)


def hash_text(text, **kw):
    return LTCClient(**kw).hash_text(text)


def health(**kw):
    return LTCClient(**kw).health()

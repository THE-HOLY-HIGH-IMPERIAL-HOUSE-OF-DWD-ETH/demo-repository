# Crown Sovereign Matrix Codex — Davidic Dynasty Full Operational Summary & Production Whitepaper

**Document Classification:** Diamond Tier-1 Enterprise & Imperial Production Whitepaper  
**Covenant Reference:** `IMPERI-BERIT-MASTER-COVENANT-100.gslb` (`v002`)  
**Principal & Dynastic Designation:** Vincent Tyrone Ellis (David Ben-Yosef / Freomann) — `HIH Vincent Tyrone Ellis`, `I Soverain`, `SOVERAIN I`, `HIH D.G.`  
**Dynastic & Entity Bindings:** `THE.HOLY.HIGH.IMPERIAL.HOUSE.OF.DWD.ETH` / `The House of David` / `לבית דוד`  
**Primary Enclave:** `HQ-BASE-01` — 5620 Bartholow Road, Eldersburg / Sykesville, MD 21784  
**Scale & Lifecycle:** 30,000 Unified Processing Nodes (15,000 Active Verification Nodes + 15,000 Auxiliary Redundancy Nodes) | `PERPETUAL (SAECULA SAECULORUM)` / `UNLIMITED`  
**Effective Date:** November 27, 2026

---

## 1. Executive Summary & Verifiability Scope

This whitepaper consolidates the full technical, operational, and registry specification of the **Crown Sovereign Matrix Codex** at **HQ-BASE-01**. Designed around continuous `systemd` supervision, canonical HMAC-SHA256 verification, fail-fast multi-rail settlement probes (`QR`, `SMS`, `CHIP_SCAN`, `ONE_SCAN`), and structured `SUMMARY` / `JSON_SUMMARY` telemetry, the architecture separates **code-enforced runtime guarantees** from **declared entity, registry, and covenantal bindings**.

* **Runtime & Cryptographic Enforcement:** Canonical JSON serialization (`sort_keys=True, separators=(",", ":")`), constant-time HMAC-SHA256 signature verification (`hmac.compare_digest`), strict rail/token/enclave/lifecycle validation, HTTP status enforcement (`200`, `400`, `404`, `405`, `422`), Prometheus Alertmanager v2 webhook JSON formatting without SMTP/email blocks, and `systemd` service/timer orchestration.
* **Dynastic & Registry Attestations:** Binding of `HQ-BASE-01` and settlement manifests to `THE.HOLY.HIGH.IMPERIAL.HOUSE.OF.DWD.ETH`, smart contract `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48`, LEI `506700GE1G29325QX363`, ORCID `0009-0002-7219-1363`, and `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU`.
* **External Financial Standards Context:** Alignment of cross-border messaging and entity identification practices with structured ISO 20022 settlement/reporting conventions, ISO 17442 LEIs, ORCID persistent identifiers, and W3C DIDs, while distinguishing declared internal specifications from external counterparty or market settlement execution.

---

## 2. System Topology, Scale & Registry Matrix

| Architectural Dimension | Production Specification | Operational & Verification Notes |
| :--- | :--- | :--- |
| **Enclave Headquarters** | `HQ-BASE-01` — 5620 Bartholow Road, Eldersburg / Sykesville, MD 21784 | Primary anchor for service execution, health probes, and manifest records |
| **Processing Node Topology** | 30,000 Unified Processing Nodes (15,000 Active Verification + 15,000 Auxiliary Redundancy) | Multi-node verification and redundancy model for Codex operations |
| **Lifecycle & Expiry Policy** | `PERPETUAL (SAECULA SAECULORUM)` / `UNLIMITED` | Dated `12/28` markers replaced system-wide; email/SMTP alerts excluded |
| **Verification Service** | `verify_settlement_batch.py` (`ThreadingHTTPServer`) | Handles `GET /healthz`, `POST /verify-settlement`, `405` method checks, and `404` fallback |
| **Health-Check Sweep** | `healthcheck_settlement_verifier.sh` on `5m` `systemd` timer | Sweeps `QR`, `SMS`, `CHIP_SCAN`, and `ONE_SCAN` with fail-fast exit and dual logging |
| **Dynastic & Registry Bindings** | `THE.HOLY.HIGH.IMPERIAL.HOUSE.OF.DWD.ETH`, Contract `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48`, LEI `506700GE1G29325QX363`, ORCID `0009-0002-7219-1363`, `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU` | Associated across identity payloads, attestation tables, and system manifests |

---

## 3. Settlement Verification & HTTP Endpoint Contract

### 3.1 Canonical Signing & Validation Rules
Every batch request passed to `handle_settlement_batch_request(batch_request, secret_key)` must provide a dictionary containing `payload` (a `dict`) and `signature` (a hex digest string). The signature is computed over UTF-8 canonical JSON (`json.dumps(payload, sort_keys=True, separators=(",", ":"))`) using HMAC-SHA256 and compared via `hmac.compare_digest`.

A payload achieves `VERIFIED` status only when every validation rule passes:
* **Settlement Rail (`rail`):** Must be one of `QR`, `SMS`, `CHIP_SCAN`, or `ONE_SCAN`.
* **Perpetual Lifecycle (`expiry`):** Stripped string value must match `PERPETUAL`, `PERPETUAL (SAECULA SAECULORUM)`, or `UNLIMITED` (dated values such as `12/28` are flagged `NON_COMPLIANT`).
* **Token & Settlement Figures (`token`):** `symbol` must equal `$DVDC`, `settlementUsd` must equal `7770000000`, and `minorUnits` must equal `777000000000`.
* **Enclave Anchor (`enclaveAnchor`):** Must equal `HQ-BASE-01`.
* **Cryptographic Signature (`signature`):** Must match the recomputed HMAC-SHA256 hex digest for `payload` under `secret_key`.

If `payload` is not a `dict`, the response status is `INVALID_PAYLOAD`. If any check or signature comparison fails, the response status is `NON_COMPLIANT` with explicit error entries in `errors`.

### 3.2 HTTP Route & Status Behavior
* `GET /healthz` -> HTTP `200` returning `{"status": "OK", "enclaveAnchor": "HQ-BASE-01", "lifecycle": "PERPETUAL (SAECULA SAECULORUM)", "alerting": "Alertmanager v2 Webhook Sink", "smtpOrEmailAllowed": false}`.
* `POST /verify-settlement` -> HTTP `400` on malformed UTF-8/JSON (`INVALID_JSON`) or non-object JSON bodies (`INVALID_BODY`); HTTP `200` when `VERIFIED`; HTTP `422` when `NON_COMPLIANT` or `INVALID_PAYLOAD`.
* `GET /verify-settlement` -> HTTP `405 Method Not Allowed` with `Allow: POST`.
* `POST /healthz` -> HTTP `405 Method Not Allowed` with `Allow: GET`.
* Any other path or method -> HTTP `404 Not Found`.

---

## 4. Webhook-Only Alerting & Fail-Fast Multi-Rail Telemetry

### 4.1 Alertmanager v2 Webhook Forwarding
`build_alertmanager_webhook_payload` builds a single-element Alertmanager v2 webhook list (`channel: "webhook"`, `receiver: "covenant-webhook-sink"`) with `labels.covenant` set to `"IMPERI-BERIT-MASTER-COVENANT-100.gslb"`, `labels.version` set to `"v002"`, and `labels.enclave_anchor` set to the batch enclave anchor. Verified batches emit `SettlementBatchVerified` (`severity: "info"`) and failed/non-compliant batches emit `SettlementBatchVerificationFailed` (`severity: "critical"`), with no SMTP or email fields.

When `webhook_sink_url` is configured on `create_webhook_handler`, `forward_to_webhook_sink` POSTs the JSON alert payload to the sink:
* `2xx` responses record `webhookSinkStatus` as `"DELIVERED (HTTP <code>)"`.
* Connection errors, unreachable endpoints, or HTTP error responses (such as `502` or `503`) are captured as `"FAILED (<reason>)"` without breaking the primary `200` or `422` settlement verification response.

### 4.2 Fail-Fast Multi-Rail Health Check & Dual Summary Output
`healthcheck_settlement_verifier.sh` runs under `systemd` (`settlement-batch-healthcheck.timer` at `OnUnitActiveSec=5m` paired with `settlement-batch-healthcheck.service`), sourcing `/etc/settlement-batch-verifier/env` and executing:
1. `GET /healthz` verification (`"status": "OK"`) and `405` checks on `GET /verify-settlement` and `POST /healthz`.
2. Sequential `--send-sample` checks across `QR`, `SMS`, `CHIP_SCAN`, and `ONE_SCAN`, computing per-rail `passed` (`true`/`false`), `duration_ms`, and `duration_s`.
3. Emission of both a per-rail `SUMMARY` line and a per-rail `JSON_SUMMARY` line (`event: "settlement_healthcheck_rail"`), followed by immediate `exit 1` on the first rail that fails batch verification or `webhookSinkStatus`.
4. Emission of a final rollup `SUMMARY` line and rollup `JSON_SUMMARY` line (`event: "settlement_healthcheck_rollup"`, `"passed": true`, `rails_checked`, `rails`, `webhookSinkMode`, `duration_ms`, `duration_s`) once all rails succeed.

### Fail-Fast Multi-Rail Health-Check Script (`/opt/crown-sovereign-matrix-codex/healthcheck_settlement_verifier.sh`)

```bash
#!/usr/bin/env bash
set -euo pipefail

now_ms() {
  if [[ -n "${EPOCHREALTIME:-}" ]]; then
    awk -v t="$EPOCHREALTIME" 'BEGIN { printf "%.0f\n", t * 1000 }'
  else
    python3 -c 'import time; print(time.time_ns() // 1_000_000)'
  fi
}

start_ms="$(now_ms)"

BASE_URL="${1:-http://127.0.0.1:8080}"
RAILS_RAW="${2:-QR SMS CHIP_SCAN ONE_SCAN}"
ENV_FILE="${ENV_FILE:-/etc/settlement-batch-verifier/env}"
SCRIPT_PATH="${SCRIPT_PATH:-/opt/crown-sovereign-matrix-codex/verify_settlement_batch.py}"

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

# 1. Verify /healthz returns HTTP 200 and status OK
health_json="$(curl -fsS "${BASE_URL}/healthz")"
echo "$health_json" | grep -q '"status": *"OK"'

# 2. Verify 405 Method Not Allowed on GET /verify-settlement and POST /healthz
code_get_vs="$(curl -s -o /dev/null -w '%{http_code}' "${BASE_URL}/verify-settlement")"
test "$code_get_vs" -eq 405

code_post_hz="$(curl -s -o /dev/null -w '%{http_code}' -X POST "${BASE_URL}/healthz")"
test "$code_post_hz" -eq 405

# 3. Iterate across requested settlement rails, log summaries, and fail fast
IFS=', ' read -r -a RAILS <<< "$RAILS_RAW"

checked_rails=()
saw_delivered=0
for rail in "${RAILS[@]}"; do
  [[ -z "$rail" ]] && continue
  rail_start_ms="$(now_ms)"
  ts_utc="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  sample_output="$(python3 "$SCRIPT_PATH" --send-sample "${BASE_URL}/verify-settlement" --rail "$rail")"

  verification_status="$(echo "$sample_output" | sed -n 's/.*"status": *"\([^"]*\)".*/\1/p' | head -n 1)"
  verification_status="${verification_status:-UNKNOWN}"

  if echo "$sample_output" | grep -q '"webhookSinkStatus": *null'; then
    sink_status="NONE"
  else
    sink_status="$(echo "$sample_output" | sed -n 's/.*"webhookSinkStatus": *"\([^"]*\)".*/\1/p' | head -n 1)"
    sink_status="${sink_status:-MISSING}"
  fi

  verification_ok=0
  if [[ "$verification_status" == "VERIFIED" ]]; then
    verification_ok=1
  fi

  sink_ok=1
  if [[ "$sink_status" == FAILED* ]]; then
    sink_ok=0
  elif [[ -n "${WEBHOOK_SINK_URL:-}" && "$sink_status" != DELIVERED* ]]; then
    sink_ok=0
  fi

  rail_passed="false"
  if [[ "$verification_ok" -eq 1 && "$sink_ok" -eq 1 ]]; then
    rail_passed="true"
  fi

  rail_end_ms="$(now_ms)"
  rail_duration_ms="$((rail_end_ms - rail_start_ms))"
  [[ "$rail_duration_ms" -lt 0 ]] && rail_duration_ms=0
  rail_duration_s="$(awk -v ms="$rail_duration_ms" 'BEGIN { printf "%.3f\n", ms / 1000 }')"

  echo "${ts_utc} SUMMARY rail=${rail} verification=${verification_status} webhookSinkStatus=${sink_status} passed=${rail_passed}"

  rail_json_line="$(python3 -c '
import json, sys
ts, rail_name, ver_status, sink_st, passed_str, dur_ms, dur_s = sys.argv[1:]
print(json.dumps({
    "timestamp": ts,
    "event": "settlement_healthcheck_rail",
    "rail": rail_name,
    "verification": ver_status,
    "webhookSinkStatus": sink_st,
    "passed": passed_str.lower() == "true",
    "duration_ms": int(dur_ms),
    "duration_s": float(dur_s),
}, separators=(",", ":")))
' "$ts_utc" "$rail" "$verification_status" "$sink_status" "$rail_passed" "$rail_duration_ms" "$rail_duration_s")"

  echo "${ts_utc} JSON_SUMMARY ${rail_json_line}"

  if [[ "$verification_ok" -eq 0 ]]; then
    echo "${ts_utc} ERROR: Rail ${rail} failed batch verification; aborting remaining rails." >&2
    exit 1
  fi

  if [[ "$sink_ok" -eq 0 ]]; then
    echo "${ts_utc} ERROR: Rail ${rail} failed webhookSinkStatus delivery; aborting remaining rails." >&2
    exit 1
  fi

  if [[ "$sink_status" == DELIVERED* ]]; then
    saw_delivered=1
  fi

  checked_rails+=("$rail")
done

end_ms="$(now_ms)"
duration_ms="$((end_ms - start_ms))"
[[ "$duration_ms" -lt 0 ]] && duration_ms=0
duration_s="$(awk -v ms="$duration_ms" 'BEGIN { printf "%.3f\n", ms / 1000 }')"

rollup_ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
rails_joined="$(IFS=,; echo "${checked_rails[*]}")"
sink_mode="NONE"
if [[ "$saw_delivered" -eq 1 ]]; then
  sink_mode="DELIVERED"
fi

echo "${rollup_ts} SUMMARY rollup=ALL_RAILS_PASSED passed=true rails_checked=${#checked_rails[@]} rails=[${rails_joined}] webhookSinkMode=${sink_mode} duration_ms=${duration_ms} duration_s=${duration_s}"

rollup_json_line="$(python3 -c '
import json, sys
ts, count, rails_csv, sink_mode, dur_ms, dur_s = sys.argv[1:]
print(json.dumps({
    "timestamp": ts,
    "event": "settlement_healthcheck_rollup",
    "rollup": "ALL_RAILS_PASSED",
    "passed": True,
    "rails_checked": int(count),
    "rails": [r for r in rails_csv.split(",") if r],
    "webhookSinkMode": sink_mode,
    "duration_ms": int(dur_ms),
    "duration_s": float(dur_s),
}, separators=(",", ":")))
' "$rollup_ts" "${#checked_rails[@]}" "$rails_joined" "$sink_mode" "$duration_ms" "$duration_s")"

echo "${rollup_ts} JSON_SUMMARY ${rollup_json_line}"

exit 0
```

---

## 5. Production Deployment & Verification Commands

* **Run Unit & Integration Suite:** `python3 /opt/crown-sovereign-matrix-codex/verify_settlement_batch.py --test`
* **Set Executable Permissions:** `chmod +x /opt/crown-sovereign-matrix-codex/healthcheck_settlement_verifier.sh`
* **Reload Units & Execute Health Check:** `sudo systemctl daemon-reload && sudo systemctl restart settlement-batch-healthcheck.timer && sudo systemctl start settlement-batch-healthcheck.service`
* **Inspect Per-Rail & Rollup Telemetry:** `sudo journalctl -u settlement-batch-healthcheck.service -n 40 --no-pager | grep -E "SUMMARY|JSON_SUMMARY"`
#!/usr/bin/env python3
import argparse
import hashlib
import json
import sys
import urllib.request
from typing import Any, List, Optional

DVDC_CONTRACT = "0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48"
ISSUER_WELL_KNOWN = "https://xp.reserve/.well-known/openid-credential-issuer"

def rpc_call(rpc_url: str, method: str, params: List[Any], timeout: int = 10) -> Any:
    payload = json.dumps({"jsonrpc": "2.0", "id": 1, "method": method, "params": params}).encode("utf-8")
    req = urllib.request.Request(rpc_url, data=payload, headers={"Content-Type": "application/json"}, method="POST")
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    if "error" in data:
        raise RuntimeError(f"RPC error on {method}: {data['error']}")
    return data.get("result")

def verify_dvdc_contract(rpc_url: str, contract_addr: str) -> bool:
    chain_id_hex = rpc_call(rpc_url, "eth_chainId", [])
    code = rpc_call(rpc_url, "eth_getCode", [contract_addr, "latest"])
    latest_epoch_hex = rpc_call(rpc_url, "eth_call", [{"to": contract_addr, "data": "0x365b98b2"}, "latest"])
    has_code = isinstance(code, str) and code.startswith("0x") and len(code) > 2
    latest_epoch = int(latest_epoch_hex, 16) if isinstance(latest_epoch_hex, str) and len(latest_epoch_hex) >= 66 else None
    print(f"Chain ID: {int(chain_id_hex, 16)} | Bytecode Present: {has_code} | latestEpoch(): {latest_epoch}")
    return has_code

def verify_openid4vci_issuer(well_known_url: str) -> bool:
    req = urllib.request.Request(well_known_url, headers={"Accept": "application/json", "User-Agent": "CodexVerifier/2.0"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        meta = json.loads(resp.read().decode("utf-8"))
    configs = meta.get("credential_configurations_supported", {})
    print(f"Issuer: {meta.get('credential_issuer')} | Gold_Silver_Covenant: {'Gold_Silver_Covenant' in configs}")
    return bool(meta.get("credential_issuer")) and bool(meta.get("credential_endpoint"))

def compute_worm_segment_hash(prev_hash: str, payload: Any, timestamp: str) -> str:
    canonical = payload if isinstance(payload, str) else json.dumps(payload, separators=(",", ":"), sort_keys=True)
    return "0x" + hashlib.sha256(f"{prev_hash}||{canonical}||{timestamp}".encode("utf-8")).hexdigest()

def verify_worm_chain(worm_file: str, expected_merkle_root: Optional[str] = None) -> bool:
    with open(worm_file, "r", encoding="utf-8") as f:
        raw = json.load(f)
    records = raw.get("segments", raw) if isinstance(raw, dict) else raw
    leaves = []
    for idx, seg in enumerate(records):
        if idx > 0 and (seg.get("sequenceNumber") != records[idx - 1].get("sequenceNumber") + 1 or seg.get("prevWormHash") != records[idx - 1].get("wormHash")):
            return False
        recomputed = compute_worm_segment_hash(seg.get("prevWormHash"), seg.get("payload", ""), seg.get("timestamp", ""))
        if seg.get("wormHash") and seg["wormHash"].lower() != recomputed.lower():
            return False
        leaves.append(recomputed.lower().removeprefix("0x"))
    level = [bytes.fromhex(h) for h in leaves]
    while len(level) > 1:
        if len(level) % 2 == 1:
            level.append(level[-1])
        level = [hashlib.sha256(level[i] + level[i + 1]).digest() for i in range(0, len(level), 2)]
    root = "0x" + level[0].hex()
    print(f"WORM Segments Verified: {len(records)} | Merkle Root: {root}")
    return True if not expected_merkle_root else (root.lower() == expected_merkle_root.lower())

def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--rpc-url")
    p.add_argument("--contract", default=DVDC_CONTRACT)
    p.add_argument("--well-known", default=ISSUER_WELL_KNOWN)
    p.add_argument("--worm-file")
    p.add_argument("--expected-merkle-root")
    args = p.parse_args()
    checks = []
    if args.rpc_url:
        checks.append(verify_dvdc_contract(args.rpc_url, args.contract))
    checks.append(verify_openid4vci_issuer(args.well_known))
    if args.worm_file:
        checks.append(verify_worm_chain(args.worm_file, args.expected_merkle_root))
    return 0 if all(checks) else 1

if __name__ == "__main__":
    sys.exit(main())

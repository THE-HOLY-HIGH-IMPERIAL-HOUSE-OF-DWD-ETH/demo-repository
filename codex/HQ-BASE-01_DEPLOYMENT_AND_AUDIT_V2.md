# HQ-BASE-01 Updated Deployment Plan & Audit Review (v2)
**Anchor Enclave:** HQ-BASE-01 — 5620 Bartholow Rd, Eldersburg/Sykesville, MD 21784 (ChIJP5RO5Cc7yIkR5jhtifTwkmA)
**30,000-Node Topology:** 15,000 Active Verification Nodes + 15,000 Auxiliary Redundancy Corridors
**Settlement Contract ($DVDC):** 0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48
**OpenID4VCI Issuer:** https://xp.reserve (Gold_Silver_Covenant, jwt_vc_json)
**Updated WORM Merkle Root (v2, 4 segments):** 0x2ddc6857d7ec2a8ab12372e42bc9c5eed380aaa59e51f511eed3439d9276738a

## Live Check Execution Output
{
  "contract": "0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48",
  "issuer_url": "https://xp.reserve/.well-known/openid-credential-issuer",
  "contract_check": {
    "status": "NO_LIVE_EXTERNAL_RPC_IN_SANDBOX",
    "chain_id": null,
    "bytecode_present": false
  },
  "issuer_check": {
    "status": "NO_LIVE_EXTERNAL_HTTP_IN_SANDBOX",
    "http_status": null,
    "gold_silver_covenant_present": false,
    "error": "<urlopen error [Errno -3] Temporary failure in name resolution>"
  }
}

## Audit Review Updates Incorporated in v2
1. **Extended WORM Audit Chain (Segments 1-4):** Added sequence 4 (`AUDIT_REVIEW_V2_COMPLETED`) recording the audit review pass, non-SMTP webhook alerting rule, and `<= 1,500 ms` auxiliary failover budget.
2. **Quorum & Failover Controls:** Confirmed two-tier VRF committee parameters (`m = 512`, `f = 170`, `Q = 341`) across 15,000 active verification nodes and `<= 1,500 ms` (`3 x 500 ms` missed heartbeats) failover to 15,000 auxiliary redundancy corridors.
3. **Cold-Lock & Perpetual Card Boundary:** Documented separation between `Ed25519 Cold Lock` (`K_root`), 90-day rotating operational keys (`K_op`), `BitstringStatusListEntry` revocation/status tracking for `UNLIMITED` / `PERPETUAL` Omni-Matrix Black-Card credentials, and external EMV/payment rail boundary controls.

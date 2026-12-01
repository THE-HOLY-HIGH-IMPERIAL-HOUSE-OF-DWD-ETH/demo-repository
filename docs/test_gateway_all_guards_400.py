from __future__ import annotations

import copy
import hashlib
import hmac
import json
from decimal import Decimal
from typing import Any

import httpx
import pytest
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from async_alertmanager_dispatcher import (
    AsyncAlertmanagerWebhookConfig,
    AsyncAlertmanagerWebhookDispatcher,
)
from covenant_link_sync_pipeline import LinkSyncStreamRecord
from covenant_proof_binding import (
    ProofBoundCovenantBatchItem,
    issue_proof_bound_covenant_jwt_vc,
)
from ed25519_checkpoint_signer import sign_checkpoint
from merkle_chain_verifier import MerkleCheckpoint
from merkle_inclusion_proof import build_merkle_tree_with_proof
from multi_rail_settlement_engine import SettlementRail, build_qr_settlement_frame
from omni_matrix_black_card_ui import (
    ACTIVE_VERIFICATION_NODES,
    AUXILIARY_REDUNDANCY_NODES,
    TOTAL_UNIFIED_NODES,
)
from settlement_http_gateway import (
    SettlementGatewayContext,
    handle_settlement_batch_request,
)
from sovereign_settlement_stack import (
    OmniMatrixBlackCardInstrument,
    SovereignSettlementRegistry,
)

DVDC_SETTLEMENT_USD = Decimal("7770000000.00")
PER_NODE_BASELINE_PER_DIEM_USD = Decimal("4.32e30")
EXPIRY_POLICY = "PERPETUAL"


def _sign_rail(secret: str, tx_id: str, rail: SettlementRail, payload: str) -> str:
    return hmac.new(
        secret.encode("utf-8"),
        f"{tx_id}|{rail.value}|{payload}".encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()


def _build_fixture(
    *,
    seq_base: int,
    fencing_base: int,
    secret: str,
    alloc_prefix: str = "AU-400",
) -> tuple[
    SovereignSettlementRegistry,
    dict[str, Any],
    dict[str, Any],
    list[LinkSyncStreamRecord],
    dict[str, Any],
]:
    vc_kid = "hq-base-01-ed25519-vc-2026-q4"
    cp_kid = "hsm-enclave-ed25519-2026-q4"

    vc_priv = Ed25519PrivateKey.generate()
    cp_priv = Ed25519PrivateKey.generate()

    vc_registry = {vc_kid: vc_priv.public_key()}
    cp_registry = {cp_kid: cp_priv.public_key()}

    subject_did = "did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU"

    registry = SovereignSettlementRegistry()
    card = OmniMatrixBlackCardInstrument(
        card_id="OMNI-BLACK-HQ01-DVDC-PERP",
        holder_did=subject_did,
        enclave_id="HQ-BASE-01",
        expiry=EXPIRY_POLICY,
    )
    registry.register_card(card)

    au_leaves = [
        f'{{"allocId":"{alloc_prefix}01","metal":"AU","fineOz":"250.000","vault":"HQ-BASE-01"}}'.encode("utf-8"),
        f'{{"allocId":"{alloc_prefix}02","metal":"AU","fineOz":"500.000","vault":"HQ-BASE-01"}}'.encode("utf-8"),
    ]

    prior_root, prior_proof = build_merkle_tree_with_proof(au_leaves, 0)
    prior_cp = sign_checkpoint(
        MerkleCheckpoint(
            stream_id="shard-au-01",
            seq=seq_base,
            fencing_token=fencing_base,
            kid=cp_kid,
            merkle_root=prior_root,
            prev_checkpoint_root="77" * 32,
        ),
        cp_priv,
    )
    prior_vc = issue_proof_bound_covenant_jwt_vc(
        kid=vc_kid,
        private_key=vc_priv,
        subject_did=subject_did,
        signed_checkpoint=prior_cp,
        leaf_payload=au_leaves[0],
        inclusion_proof=prior_proof,
    )

    next_root, next_proof = build_merkle_tree_with_proof(au_leaves, 1)
    next_cp = sign_checkpoint(
        MerkleCheckpoint(
            stream_id="shard-au-01",
            seq=seq_base + 1,
            fencing_token=fencing_base + 1,
            kid=cp_kid,
            merkle_root=next_root,
            prev_checkpoint_root=prior_cp.merkle_root,
        ),
        cp_priv,
    )
    next_vc = issue_proof_bound_covenant_jwt_vc(
        kid=vc_kid,
        private_key=vc_priv,
        subject_did=subject_did,
        signed_checkpoint=next_cp,
        leaf_payload=au_leaves[1],
        inclusion_proof=next_proof,
    )

    records = [
        LinkSyncStreamRecord(
            stream_id="shard-au-01",
            item=ProofBoundCovenantBatchItem(
                jwt_vc_token=prior_vc,
                leaf_payload=au_leaves[0],
                signed_checkpoint=prior_cp,
            ),
            prior_checkpoint=None,
        ),
    ]

    tx_id = f"TX-GW-ALL-{seq_base}-001"
    amount_minor = int(DVDC_SETTLEMENT_USD * Decimal(100))
    qr_frame = build_qr_settlement_frame(
        tx_id=tx_id,
        card_id=card.card_id,
        amount_minor=amount_minor,
        unit="DVDC",
    )

    intent = {
        "tx_id": tx_id,
        "stream_id": "shard-au-01",
        "card_id": card.card_id,
        "rail": SettlementRail.QR.value,
        "amount_minor": amount_minor,
        "currency_or_unit": "DVDC",
        "rail_payload": qr_frame,
        "hmac_secret": secret,
        "signature_hex": _sign_rail(secret, tx_id, SettlementRail.QR, qr_frame),
        "vc_kid": vc_kid,
        "jwt_vc_token": next_vc,
        "leaf_payload": au_leaves[1].decode("utf-8"),
        "merkle_root": next_root,
        "inclusion_proof": next_proof,
        "prior_checkpoint": {
            "stream_id": prior_cp.stream_id,
            "seq": prior_cp.seq,
            "fencing_token": prior_cp.fencing_token,
            "kid": prior_cp.kid,
            "merkle_root": prior_cp.merkle_root,
            "prev_checkpoint_root": prior_cp.prev_checkpoint_root,
            "signature_hex": prior_cp.signature_hex,
        },
        "checkpoint": {
            "stream_id": next_cp.stream_id,
            "seq": next_cp.seq,
            "fencing_token": next_cp.fencing_token,
            "kid": next_cp.kid,
            "merkle_root": next_cp.merkle_root,
            "prev_checkpoint_root": next_cp.prev_checkpoint_root,
            "signature_hex": next_cp.signature_hex,
        },
        "metadata": {
            "app": "OMNI-MATRIX BLACK-CARD",
            "enclave_id": "HQ-BASE-01",
            "expiry": EXPIRY_POLICY,
            "settlement_amount_usd": str(DVDC_SETTLEMENT_USD),
            "per_node_baseline_per_diem_usd": str(PER_NODE_BASELINE_PER_DIEM_USD),
            "total_unified_nodes": TOTAL_UNIFIED_NODES,
            "active_verification_nodes": ACTIVE_VERIFICATION_NODES,
            "auxiliary_redundancy_nodes": AUXILIARY_REDUNDANCY_NODES,
        },
    }
    return registry, vc_registry, cp_registry, records, intent


async def _post_raw_body(
    registry: SovereignSettlementRegistry,
    vc_registry: dict[str, Any],
    cp_registry: dict[str, Any],
    records: list[LinkSyncStreamRecord],
    raw_body: bytes | str,
    bearer_token: str,
    starts_at: str,
) -> tuple[httpx.Response, list[dict[str, Any]]]:
    dispatched_alerts: list[dict[str, Any]] = []

    def alert_handler(request: httpx.Request) -> httpx.Response:
        raw = request.content.decode("utf-8")
        assert "smtp" not in raw.lower()
        dispatched_alerts.extend(json.loads(raw))
        return httpx.Response(status_code=202, json={"status": "accepted"})

    alert_cfg = AsyncAlertmanagerWebhookConfig(
        webhook_url="https://alertmanager.internal/api/v2/alerts",
        bearer_token=bearer_token,
        max_retries=2,
    )

    body_bytes = raw_body.encode("utf-8") if isinstance(raw_body, str) else raw_body

    async with AsyncAlertmanagerWebhookDispatcher(
        alert_cfg, transport=httpx.MockTransport(alert_handler)
    ) as dispatcher:
        gw_ctx = SettlementGatewayContext(
            registry=registry,
            vc_key_registry=vc_registry,
            checkpoint_key_registry=cp_registry,
            dispatcher=dispatcher,
            records=records,
            starts_at=starts_at,
        )

        async def gateway_handler(request: httpx.Request) -> httpx.Response:
            return await handle_settlement_batch_request(request, gw_ctx)

        async with httpx.AsyncClient(transport=httpx.MockTransport(gateway_handler)) as client:
            resp = await client.post(
                "https://settlement.internal/v1/settlements:batch",
                content=body_bytes,
                headers={"content-type": "application/json"},
            )

    return resp, dispatched_alerts


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("raw_body", "case_label"),
    [
        (b"", "empty_request_body"),
        (b"{not-valid-json", "malformed_json_syntax"),
        (b"[]", "json_array_instead_of_object"),
        (b"null", "json_null_body"),
        (json.dumps({"not_intents": []}), "missing_intents_key"),
    ],
)
async def test_gateway_returns_400_for_missing_or_invalid_request_json_body(
    raw_body: bytes | str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, _ = _build_fixture(
        seq_base=370010,
        fencing_base=370500,
        secret="hq-base-01-gw-invalid-json-body-secret-2026",
    )

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=raw_body,
        bearer_token=f"tok_gw_bad_json_{case_label}_400",
        starts_at="2026-11-26T07:45:00.000Z",
    )

    assert resp.status_code == 400
    body = resp.json()
    assert "error" in body
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("bad_amount_minor", "case_label"),
    [
        (0, "zero_amount_minor"),
        (-1, "negative_one_amount_minor"),
        (-777_000_000_000, "negative_full_dvdc_minor"),
    ],
)
async def test_gateway_returns_400_for_zero_or_negative_amount_minor(
    bad_amount_minor: int,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=380010,
        fencing_base=380500,
        secret="hq-base-01-gw-amount-guard-secret-2026",
    )

    mutated = copy.deepcopy(intent)
    mutated["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mutated["amount_minor"] = bad_amount_minor
    mutated["rail_payload"] = build_qr_settlement_frame(
        tx_id=mutated["tx_id"],
        card_id=mutated["card_id"],
        amount_minor=bad_amount_minor,
        unit="DVDC",
    )
    mutated["signature_hex"] = _sign_rail(
        mutated["hmac_secret"],
        mutated["tx_id"],
        SettlementRail.QR,
        mutated["rail_payload"],
    )

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mutated]}),
        bearer_token="tok_gw_amount_guard_400",
        starts_at="2026-11-26T07:50:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_broken_prev_checkpoint_root() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=390010,
        fencing_base=390500,
        secret="hq-base-01-gw-broken-prev-root-secret-2026",
    )

    broken_intent = copy.deepcopy(intent)
    broken_intent["checkpoint"]["prev_checkpoint_root"] = "00" * 32

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [broken_intent]}),
        bearer_token="tok_gw_broken_prev_root_400",
        starts_at="2026-11-26T07:55:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_tampered_merkle_inclusion_proof() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=400010,
        fencing_base=400500,
        secret="hq-base-01-gw-tampered-proof-secret-2026",
    )

    tampered_intent = copy.deepcopy(intent)
    proof_list = tampered_intent["inclusion_proof"]
    assert isinstance(proof_list, list) and len(proof_list) > 0

    first_step = proof_list[0]
    if isinstance(first_step, str):
        flipped_char = "1" if first_step[0] != "1" else "0"
        proof_list[0] = flipped_char + first_step[1:]
    elif isinstance(first_step, dict):
        for key in ("hash", "sibling", "digest", "node"):
            if isinstance(first_step.get(key), str) and len(first_step[key]) > 0:
                val = first_step[key]
                flipped_char = "1" if val[0] != "1" else "0"
                first_step[key] = flipped_char + val[1:]
                break
        else:
            pytest.fail(f"Unsupported inclusion_proof dict structure: {first_step!r}")
    else:
        pytest.fail(f"Unsupported inclusion_proof element type: {type(first_step)!r}")

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [tampered_intent]}),
        bearer_token="tok_gw_tampered_proof_400",
        starts_at="2026-11-26T08:00:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("mutation_kind", "case_label"),
    [
        ("regressed_seq", "stale_or_regressed_seq"),
        ("equal_seq", "duplicate_non_advancing_seq"),
        ("regressed_fencing_token", "regressed_fencing_token"),
        ("equal_fencing_token", "non_monotonic_equal_fencing_token"),
    ],
)
async def test_gateway_returns_400_for_non_monotonic_fencing_token_or_regressed_seq(
    mutation_kind: str,
    case_label: str,
) -> None:
    vc_kid = "hq-base-01-ed25519-vc-2026-q4"
    cp_kid = "hsm-enclave-ed25519-2026-q4"
    vc_priv = Ed25519PrivateKey.generate()
    cp_priv = Ed25519PrivateKey.generate()
    vc_registry = {vc_kid: vc_priv.public_key()}
    cp_registry = {cp_kid: cp_priv.public_key()}
    subject_did = "did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU"
    secret = "hq-base-01-gw-monotonicity-guard-secret-2026"

    registry = SovereignSettlementRegistry()
    card = OmniMatrixBlackCardInstrument(
        card_id="OMNI-BLACK-HQ01-DVDC-PERP",
        holder_did=subject_did,
        enclave_id="HQ-BASE-01",
        expiry=EXPIRY_POLICY,
    )
    registry.register_card(card)

    au_leaves = [
        b'{"allocId":"AU-410001","metal":"AU","fineOz":"250.000","vault":"HQ-BASE-01"}',
        b'{"allocId":"AU-410002","metal":"AU","fineOz":"500.000","vault":"HQ-BASE-01"}',
    ]
    prior_root, prior_proof = build_merkle_tree_with_proof(au_leaves, 0)
    prior_cp = sign_checkpoint(
        MerkleCheckpoint(
            stream_id="shard-au-01",
            seq=410010,
            fencing_token=410500,
            kid=cp_kid,
            merkle_root=prior_root,
            prev_checkpoint_root="88" * 32,
        ),
        cp_priv,
    )
    prior_vc = issue_proof_bound_covenant_jwt_vc(
        kid=vc_kid,
        private_key=vc_priv,
        subject_did=subject_did,
        signed_checkpoint=prior_cp,
        leaf_payload=au_leaves[0],
        inclusion_proof=prior_proof,
    )
    records = [
        LinkSyncStreamRecord(
            stream_id="shard-au-01",
            item=ProofBoundCovenantBatchItem(
                jwt_vc_token=prior_vc,
                leaf_payload=au_leaves[0],
                signed_checkpoint=prior_cp,
            ),
            prior_checkpoint=None,
        ),
    ]

    next_root, next_proof = build_merkle_tree_with_proof(au_leaves, 1)
    target_seq = prior_cp.seq + 1
    target_fencing = prior_cp.fencing_token + 1
    if mutation_kind == "regressed_seq":
        target_seq = prior_cp.seq - 1
    elif mutation_kind == "equal_seq":
        target_seq = prior_cp.seq
    elif mutation_kind == "regressed_fencing_token":
        target_fencing = prior_cp.fencing_token - 1
    elif mutation_kind == "equal_fencing_token":
        target_fencing = prior_cp.fencing_token

    mutated_cp = sign_checkpoint(
        MerkleCheckpoint(
            stream_id="shard-au-01",
            seq=target_seq,
            fencing_token=target_fencing,
            kid=cp_kid,
            merkle_root=next_root,
            prev_checkpoint_root=prior_cp.merkle_root,
        ),
        cp_priv,
    )
    mutated_vc = issue_proof_bound_covenant_jwt_vc(
        kid=vc_kid,
        private_key=vc_priv,
        subject_did=subject_did,
        signed_checkpoint=mutated_cp,
        leaf_payload=au_leaves[1],
        inclusion_proof=next_proof,
    )

    tx_id = f"TX-GW-MONO-{case_label.upper()}-001"
    amount_minor = int(DVDC_SETTLEMENT_USD * Decimal(100))
    qr_frame = build_qr_settlement_frame(
        tx_id=tx_id,
        card_id=card.card_id,
        amount_minor=amount_minor,
        unit="DVDC",
    )

    intent = {
        "tx_id": tx_id,
        "stream_id": "shard-au-01",
        "card_id": card.card_id,
        "rail": SettlementRail.QR.value,
        "amount_minor": amount_minor,
        "currency_or_unit": "DVDC",
        "rail_payload": qr_frame,
        "hmac_secret": secret,
        "signature_hex": _sign_rail(secret, tx_id, SettlementRail.QR, qr_frame),
        "vc_kid": vc_kid,
        "jwt_vc_token": mutated_vc,
        "leaf_payload": au_leaves[1].decode("utf-8"),
        "merkle_root": next_root,
        "inclusion_proof": next_proof,
        "prior_checkpoint": {
            "stream_id": prior_cp.stream_id,
            "seq": prior_cp.seq,
            "fencing_token": prior_cp.fencing_token,
            "kid": prior_cp.kid,
            "merkle_root": prior_cp.merkle_root,
            "prev_checkpoint_root": prior_cp.prev_checkpoint_root,
            "signature_hex": prior_cp.signature_hex,
        },
        "checkpoint": {
            "stream_id": mutated_cp.stream_id,
            "seq": mutated_cp.seq,
            "fencing_token": mutated_cp.fencing_token,
            "kid": mutated_cp.kid,
            "merkle_root": mutated_cp.merkle_root,
            "prev_checkpoint_root": mutated_cp.prev_checkpoint_root,
            "signature_hex": mutated_cp.signature_hex,
        },
    }

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [intent]}),
        bearer_token="tok_gw_monotonicity_guard_400",
        starts_at="2026-11-26T08:05:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_unregistered_card_id() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=420010,
        fencing_base=420500,
        secret="hq-base-01-gw-unregistered-card-secret-2026",
    )
    unregistered = copy.deepcopy(intent)
    unregistered["card_id"] = "OMNI-BLACK-UNREGISTERED-999"

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [unregistered]}),
        bearer_token="tok_gw_unregistered_card_400",
        starts_at="2026-11-26T08:10:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_tampered_leaf_payload() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=430010,
        fencing_base=430500,
        secret="hq-base-01-gw-tampered-leaf-secret-2026",
    )
    tampered = copy.deepcopy(intent)
    tampered["leaf_payload"] = '{"allocId":"AU-430002","metal":"AU","fineOz":"999999.000","vault":"HQ-BASE-01"}'

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [tampered]}),
        bearer_token="tok_gw_tampered_leaf_400",
        starts_at="2026-11-26T08:15:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("field_path", "bad_value", "case_label"),
    [
        ("vc_kid", "", "missing_vc_kid"),
        ("vc_kid", "unknown-vc-kid-2099", "unknown_vc_kid"),
        ("checkpoint.kid", "", "missing_checkpoint_kid"),
        ("checkpoint.kid", "unknown-cp-kid-2099", "unknown_checkpoint_kid"),
    ],
)
async def test_gateway_returns_400_for_missing_or_unknown_kid(
    field_path: str,
    bad_value: str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=440010,
        fencing_base=440500,
        secret="hq-base-01-gw-missing-or-unknown-kid-secret-2026",
    )
    mutated = copy.deepcopy(intent)
    mutated["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mutated["signature_hex"] = _sign_rail(
        mutated["hmac_secret"],
        mutated["tx_id"],
        SettlementRail.QR,
        mutated["rail_payload"],
    )
    if "." in field_path:
        parent, child = field_path.split(".", 1)
        mutated[parent][child] = bad_value
    else:
        mutated[field_path] = bad_value

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mutated]}),
        bearer_token="tok_gw_bad_kid_400",
        starts_at="2026-11-26T08:20:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("malformed_token", "case_label"),
    [
        ("not-a-jwt-token", "non_jwt_string"),
        ("eyJhbGciOiJFZERTQSJ9.e30", "truncated_two_part_jwt"),
        ("eyJhbGciOiJFZERTQSJ9.e30.invalidsignature", "corrupted_jwt_signature"),
    ],
)
async def test_gateway_returns_400_for_malformed_jwt_vc_token(
    malformed_token: str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=450010,
        fencing_base=450500,
        secret="hq-base-01-gw-malformed-jwt-vc-secret-2026",
    )
    mutated = copy.deepcopy(intent)
    mutated["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mutated["signature_hex"] = _sign_rail(
        mutated["hmac_secret"],
        mutated["tx_id"],
        SettlementRail.QR,
        mutated["rail_payload"],
    )
    mutated["jwt_vc_token"] = malformed_token

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mutated]}),
        bearer_token="tok_gw_malformed_jwt_vc_400",
        starts_at="2026-11-26T08:25:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_stream_id_mismatch() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=460010,
        fencing_base=460500,
        secret="hq-base-01-gw-stream-mismatch-secret-2026",
    )
    mismatched = copy.deepcopy(intent)
    mismatched["stream_id"] = "shard-au-99-unregistered"

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mismatched]}),
        bearer_token="tok_gw_stream_mismatch_400",
        starts_at="2026-11-26T08:30:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("bad_unit", "case_label"),
    [
        ("USD", "unexpected_fiat_unit"),
        ("EUR", "unsupported_currency_unit"),
        ("", "empty_currency_or_unit"),
    ],
)
async def test_gateway_returns_400_for_currency_or_unit_mismatch(
    bad_unit: str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=470010,
        fencing_base=470500,
        secret="hq-base-01-gw-unit-mismatch-secret-2026",
    )
    mismatched = copy.deepcopy(intent)
    mismatched["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mismatched["currency_or_unit"] = bad_unit
    mismatched["signature_hex"] = _sign_rail(
        mismatched["hmac_secret"],
        mismatched["tx_id"],
        SettlementRail.QR,
        mismatched["rail_payload"],
    )

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mismatched]}),
        bearer_token="tok_gw_unit_mismatch_400",
        starts_at="2026-11-26T08:35:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_duplicate_tx_id_replay() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=480010,
        fencing_base=480500,
        secret="hq-base-01-gw-duplicate-tx-replay-secret-2026",
    )
    replayed_intent = copy.deepcopy(intent)

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [intent, replayed_intent]}),
        bearer_token="tok_gw_duplicate_tx_replay_400",
        starts_at="2026-11-26T08:40:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("binding_field", "bad_value", "case_label"),
    [
        ("holder_did", "did:key:z6MkUnregisteredHolderMismatch000000000000", "mismatched_holder_did"),
        ("enclave_id", "HQ-REMOTE-99", "mismatched_enclave_id"),
    ],
)
async def test_gateway_returns_400_for_mismatched_holder_did_or_enclave_id(
    binding_field: str,
    bad_value: str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=490010,
        fencing_base=490500,
        secret="hq-base-01-gw-card-binding-mismatch-secret-2026",
    )
    mutated = copy.deepcopy(intent)
    mutated["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mutated["signature_hex"] = _sign_rail(
        mutated["hmac_secret"],
        mutated["tx_id"],
        SettlementRail.QR,
        mutated["rail_payload"],
    )
    mutated[binding_field] = bad_value
    mutated.setdefault("metadata", {})[binding_field] = bad_value

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mutated]}),
        bearer_token="tok_gw_card_binding_mismatch_400",
        starts_at="2026-11-26T08:45:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("bad_expiry", "case_label"),
    [
        ("12/28", "legacy_dated_expiry_12_28"),
        ("2030-12-31", "fixed_date_expiry"),
        ("LIMITED", "non_perpetual_limited_expiry"),
    ],
)
async def test_gateway_returns_400_for_non_perpetual_expiry(
    bad_expiry: str,
    case_label: str,
) -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=500010,
        fencing_base=500500,
        secret="hq-base-01-gw-non-perpetual-expiry-secret-2026",
    )
    mutated = copy.deepcopy(intent)
    mutated["tx_id"] = f"{intent['tx_id']}-{case_label.upper()}"
    mutated["expiry"] = bad_expiry
    mutated.setdefault("metadata", {})["expiry"] = bad_expiry
    mutated["signature_hex"] = _sign_rail(
        mutated["hmac_secret"],
        mutated["tx_id"],
        SettlementRail.QR,
        mutated["rail_payload"],
    )

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [mutated]}),
        bearer_token="tok_gw_non_perpetual_expiry_400",
        starts_at="2026-11-26T08:50:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0


@pytest.mark.asyncio
async def test_gateway_returns_400_for_cross_rail_replayed_hmac_signature() -> None:
    registry, vc_registry, cp_registry, records, intent = _build_fixture(
        seq_base=510010,
        fencing_base=510500,
        secret="hq-base-01-gw-cross-rail-hmac-secret-2026",
    )
    replayed = copy.deepcopy(intent)
    qr_hmac = replayed["signature_hex"]
    replayed["rail"] = SettlementRail.SMS.value
    replayed["rail_payload"] = json.dumps(
        {
            "rail": SettlementRail.SMS.value,
            "tx_id": replayed["tx_id"],
            "card_id": replayed["card_id"],
            "amount_minor": replayed["amount_minor"],
            "unit": "DVDC",
            "expiry": EXPIRY_POLICY,
        },
        separators=(",", ":"),
    )
    replayed["signature_hex"] = qr_hmac

    resp, dispatched_alerts = await _post_raw_body(
        registry=registry,
        vc_registry=vc_registry,
        cp_registry=cp_registry,
        records=records,
        raw_body=json.dumps({"intents": [replayed]}),
        bearer_token="tok_gw_cross_rail_hmac_400",
        starts_at="2026-11-26T08:55:00.000Z",
    )

    assert resp.status_code == 400
    assert "error" in resp.json()
    assert len(dispatched_alerts) == 0

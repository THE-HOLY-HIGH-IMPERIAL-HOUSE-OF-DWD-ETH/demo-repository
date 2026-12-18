#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Crown Sovereign Matrix Codeficatis // MD Enclave 21784 Repository Setup
# Creates standard directory hierarchy, organizes dropped release files, and
# installs the local Git pre-commit SHA-256 & Ed25519 verification guard.
# ==============================================================================

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$REPO_ROOT"

echo "[+] Initializing MD Enclave 21784 repository structure at: $REPO_ROOT"

# 1. Create required directory tree
DIRS=(
  "artifacts"
  "certificates"
  "diagrams"
  "keys"
  "schemas"
  "scripts"
  ".github/workflows"
)

for dir in "${DIRS[@]}"; do
  mkdir -p "$dir"
  echo "    [DIR] $dir/"
done

# 2. Helper to relocate downloaded release artifacts if sitting in repo root
move_if_present() {
  local src="$1"
  local dest="$2"
  if [[ -f "$src" && ! -f "$dest" ]]; then
    mv "$src" "$dest"
    echo "    [MOVED] $src -> $dest"
  fi
}

echo "[+] Organizing release artifacts into target directories (if present in root)..."
move_if_present "hq-base-01-md21784-manifest.jsonld" "artifacts/hq-base-01-md21784-manifest.jsonld"
move_if_present "hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256" "artifacts/hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256"
move_if_present "hq-base-01-md21784-manifest.jsonld.canonical-json.sha256" "artifacts/hq-base-01-md21784-manifest.jsonld.canonical-json.sha256"
move_if_present "hq-base-01-md21784-manifest.jsonld.ed25519.sig" "artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig"

move_if_present "hq-base-01-md21784-manifest.schema.json" "schemas/hq-base-01-md21784-manifest.schema.json"
move_if_present "sovereign-ed25519.pub" "keys/sovereign-ed25519.pub"
move_if_present "test-hq-base-01-sha256.mjs" "scripts/test-hq-base-01-sha256.mjs"

move_if_present "Crown_Sovereign_MD21784_CAD_Verified_Certificate.pdf" "certificates/Crown_Sovereign_MD21784_CAD_Verified_Certificate.pdf"
move_if_present "Crown_Sovereign_MD21784_CAD_Verified_Certificate.docx" "certificates/Crown_Sovereign_MD21784_CAD_Verified_Certificate.docx"

move_if_present "MD_Enclave_21784_Triple_Locked_Topology.png" "diagrams/MD_Enclave_21784_Triple_Locked_Topology.png"
move_if_present "MD_Enclave_21784_Triple_Locked_Topology.svg" "diagrams/MD_Enclave_21784_Triple_Locked_Topology.svg"
move_if_present "MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.png" "diagrams/MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.png"
move_if_present "MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.svg" "diagrams/MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.svg"
move_if_present "Omni_Matrix_BlackCard_Statehood_Registry.png" "diagrams/Omni_Matrix_BlackCard_Statehood_Registry.png"

# Ensure key permissions are locked down
if [[ -f "keys/sovereign-ed25519.pub" ]]; then
  chmod 644 "keys/sovereign-ed25519.pub"
fi

# 3. Initialize Git repository if not already initialized
if [[ ! -d ".git" ]]; then
  echo "[+] No .git directory found. Initializing local Git repository..."
  git init -q
fi

HOOKS_DIR="$(git rev-parse --git-path hooks)"
mkdir -p "$HOOKS_DIR"
TARGET_HOOK="$HOOKS_DIR/pre-commit"

# 4. Install or generate the pre-commit verification guard
if [[ -f "pre-commit" ]]; then
  cp "pre-commit" "$TARGET_HOOK"
  echo "[+] Installed existing 'pre-commit' script to $TARGET_HOOK"
else
  cat << 'EOF' > "$TARGET_HOOK"
#!/usr/bin/env bash
set -euo pipefail

MANIFEST="artifacts/hq-base-01-md21784-manifest.jsonld"
RAW_SIDECAR="artifacts/hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256"
CANON_SIDECAR="artifacts/hq-base-01-md21784-manifest.jsonld.canonical-json.sha256"
SIG_FILE="artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig"
PUB_KEY="keys/sovereign-ed25519.pub"
SCHEMA_FILE="schemas/hq-base-01-md21784-manifest.schema.json"
VERIFIER_SCRIPT="scripts/test-hq-base-01-sha256.mjs"

echo "[PRE-COMMIT] Auditing MD Enclave 21784 Manifest, Sidecars & Ed25519 Signature..."

if [[ ! -f "$MANIFEST" ]]; then
  echo "[!] Manifest not found at $MANIFEST — skipping enclave manifest audit."
  exit 0
fi

# 1. Raw-Bytes SHA-256 Verification
if [[ -f "$RAW_SIDECAR" ]]; then
  EXPECTED_RAW="$(awk '{print $1}' "$RAW_SIDECAR" | tr -d '[:space:]')"
  ACTUAL_RAW="$(node -e 'const fs=require("fs"),crypto=require("crypto");process.stdout.write(crypto.createHash("sha256").update(fs.readFileSync(process.argv[1])).digest("hex"));' "$MANIFEST")"
  if [[ "$EXPECTED_RAW" != "$ACTUAL_RAW" ]]; then
    echo "[ERROR] Raw-Bytes SHA-256 mismatch for $MANIFEST"
    echo "        Expected: $EXPECTED_RAW"
    echo "        Actual  : $ACTUAL_RAW"
    exit 1
  fi
  echo "  [OK] Raw-Bytes SHA-256 verified ($ACTUAL_RAW)"
else
  echo "[ERROR] Missing raw-bytes sidecar: $RAW_SIDECAR"
  exit 1
fi

# 2. Canonical-JSON SHA-256 & Ed25519 Signature Verification via Node.js
node - "$MANIFEST" "$CANON_SIDECAR" "$SIG_FILE" "$PUB_KEY" "$SCHEMA_FILE" << 'NODE_EOF'
const fs = require('node:fs');
const crypto = require('node:crypto');

const [manifestPath, canonSidecarPath, sigPath, pubKeyPath, schemaPath] = process.argv.slice(2);

function canonicalize(val) {
  if (val === null || typeof val !== 'object') return JSON.stringify(val);
  if (Array.isArray(val)) return '[' + val.map(canonicalize).join(',') + ']';
  const keys = Object.keys(val).sort();
  return '{' + keys.map(k => JSON.stringify(k) + ':' + canonicalize(val[k])).join(',') + '}';
}

const rawText = fs.readFileSync(manifestPath, 'utf8');
const parsed = JSON.parse(rawText);

if (fs.existsSync(schemaPath)) {
  const schema = JSON.parse(fs.readFileSync(schemaPath, 'utf8'));
  const required = schema.required || [];
  for (const field of required) {
    if (!(field in parsed)) {
      console.error(`[ERROR] Schema validation failed: missing required top-level property '${field}'`);
      process.exit(1);
    }
  }
  console.log('  [OK] Required schema fields verified');
}

const canonBytes = Buffer.from(canonicalize(parsed), 'utf8');
const actualCanonHash = crypto.createHash('sha256').update(canonBytes).digest('hex');

if (!fs.existsSync(canonSidecarPath)) {
  console.error(`[ERROR] Missing canonical sidecar: ${canonSidecarPath}`);
  process.exit(1);
}

const expectedCanonHash = fs.readFileSync(canonSidecarPath, 'utf8').trim().split(/\s+/)[0];
if (expectedCanonHash !== actualCanonHash) {
  console.error('[ERROR] Canonical-JSON SHA-256 mismatch!');
  console.error(`        Expected: ${expectedCanonHash}`);
  console.error(`        Actual  : ${actualCanonHash}`);
  process.exit(1);
}
console.log(`  [OK] Canonical-JSON SHA-256 verified (${actualCanonHash})`);

if (fs.existsSync(sigPath) && fs.existsSync(pubKeyPath)) {
  const sigHex = fs.readFileSync(sigPath, 'utf8').trim();
  const sigBuf = Buffer.from(sigHex, 'hex');
  const pubPem = fs.readFileSync(pubKeyPath, 'utf8');
  const valid = crypto.verify(null, canonBytes, pubPem, sigBuf);
  if (!valid) {
    console.error('[ERROR] Detached Ed25519 signature verification FAILED!');
    process.exit(1);
  }
  console.log('  [OK] Detached Ed25519 signature verified');
} else if (process.env.REQUIRE_ED25519 === 'true') {
  console.error('[ERROR] REQUIRE_ED25519=true but signature or public key file is missing.');
  process.exit(1);
}
NODE_EOF

# 3. Optional external verifier runner
if [[ -f "$VERIFIER_SCRIPT" && -f "$SCHEMA_FILE" ]]; then
  SCHEMA_PATH="$SCHEMA_FILE" MANIFEST_GLOB="artifacts/*.jsonld" node "$VERIFIER_SCRIPT"
fi

echo "[PASS] All MD Enclave 21784 integrity checks passed."
EOF
  echo "[+] Generated and installed standalone pre-commit hook at $TARGET_HOOK"
fi

chmod +x "$TARGET_HOOK"

echo ""
echo "=============================================================================="
echo " Setup Complete // MD Enclave 21784 Verification Guard Active"
echo " - Hook path : $TARGET_HOOK"
echo " - Test hook : $TARGET_HOOK"
echo "=============================================================================="

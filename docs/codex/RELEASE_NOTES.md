# MD Enclave 21784 — Release Notes (v1 -> v5)

- **Anchor Facility**: HQ-BASE & HQ-BASE-01 VAULTS (`5620 Bartholow Rd., Eldersburg / Sykesville, Maryland 21784`)
- **Corridor Scale**: 60,000 Independent Federated Nodes (12 Sectors x 5,000 Nodes)
- **Per-Node Baseline / Per-Diem**: `$4.32 Nonillion USD`
- **Perpetual $DVDC Allocation**: `$7,770,000,000.00 USD` (`777,000,000,000` units)
- **Release SHA256SUMS Ed25519 Public Key (Hex)**: `ff80bcb69c9c3a119116b68c00591ec5bd4b1241612f031fa8c94ee7c841de73`
- **Manifest Ed25519 Public Key (Hex)**: `f3797840f4cf17831d39e81e81992d872efc39ccfb99376c85899c46bffe3747`

## Version Progression

- **v1**: Core JSON-LD manifest, `.raw-bytes.sha256` and `.canonical-json.sha256` sidecars, Ed25519 signature, JSON Schema, and verification scripts.
- **v2**: Embedded standalone interactive HTML/CSS 3D Black-Card interface (`ui/MD_Enclave_21784_Omni_Matrix_Black_Card_3D_Interactive.html`).
- **v3**: Embedded static high-resolution `diagrams/Lock_Screen.png` (`1080x1920`) and `diagrams/Home_Screen.png` (`1920x1080`) renders with full internal `SHA256SUMS` coverage.
- **v4**: Unified top-level distribution archive bundling cross-platform verification scripts (`verify_release.sh`, `verify_release.ps1`, `verify_release.bat`) and `RELEASE_NOTES.md`.
- **v5**: Cryptographically signed release distribution adding Ed25519 signature verification (`SHA256SUMS.ed25519.sig` + `SHA256SUMS.ed25519.pub`) directly inside the verification runners prior to checksum checks.

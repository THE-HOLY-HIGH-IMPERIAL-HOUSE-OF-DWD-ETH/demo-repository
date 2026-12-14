#!/usr/bin/env bash
set -euo pipefail
mkdir -p .git/hooks
cat << 'EOF' > .git/hooks/pre-commit
#!/usr/bin/env bash
set -euo pipefail
make verify
EOF
chmod +x .git/hooks/pre-commit
echo 'Installed pre-commit verification hook.'

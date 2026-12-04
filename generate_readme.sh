#!/usr/bin/env bash
# generate_readme.sh — regenerate README.md from all Formula/*.rb and Casks/*.rb files
set -euo pipefail

FORMULA_DIR="Formula"
OUT="README.md"

# ── helpers ──────────────────────────────────────────────────────────────────

ruby_field() {
  # Extract a single-quoted or double-quoted field from a .rb file
  # Usage: ruby_field <file> <field>  → prints the value or ""
  local file="$1" field="$2"
  grep -m1 "^  ${field} " "$file" 2>/dev/null \
    | sed "s/^  ${field} ['\"]//;s/['\"]$//" \
    || true
}

# ── collect formula data ──────────────────────────────────────────────────────

declare -a NAMES DESCS HOMEPAGES VERSIONS INSTALLS

for rb in "$FORMULA_DIR"/*.rb; do
  [ -f "$rb" ] || continue

  # Formula name from filename (talosctl-oidc.rb → talosctl-oidc)
  name=$(basename "$rb" .rb)

  desc=$(ruby_field "$rb" "desc")
  homepage=$(ruby_field "$rb" "homepage")

  version=$(ruby_field "$rb" "version")
  version=${version:+v$version}
  [[ -z "$version" ]] && version="—"

  NAMES+=("$name")
  DESCS+=("$desc")
  HOMEPAGES+=("$homepage")
  VERSIONS+=("$version")
  INSTALLS+=("brew install qjoly/tap/${name}")
done

# ── render README ─────────────────────────────────────────────────────────────

cat > "$OUT" << 'HEADER'
# homebrew-tap

Homebrew tap for qjoly's tools.

## How to use

```bash
brew tap qjoly/tap
```

## Available Formulae

HEADER

# Table header
printf "| Formula | Description | Version | Install |\n" >> "$OUT"
printf "| --- | --- | --- | --- |\n" >> "$OUT"

for i in "${!NAMES[@]}"; do
  name="${NAMES[$i]}"
  desc="${DESCS[$i]}"
  homepage="${HOMEPAGES[$i]}"
  version="${VERSIONS[$i]}"
  install="${INSTALLS[$i]}"

  if [[ -n "$homepage" ]]; then
    name_cell="[\`${name}\`](${homepage})"
  else
    name_cell="\`${name}\`"
  fi

  printf "| %s | %s | %s | \`%s\` |\n" \
    "$name_cell" "$desc" "$version" "$install" >> "$OUT"
done

# ── casks ─────────────────────────────────────────────────────────────────────

CASK_DIR="Casks"

if compgen -G "$CASK_DIR/*.rb" > /dev/null; then
  printf "\n## Available Casks\n\n" >> "$OUT"
  printf "| Cask | Description | Version | Install |\n" >> "$OUT"
  printf "| --- | --- | --- | --- |\n" >> "$OUT"

  for rb in "$CASK_DIR"/*.rb; do
    name=$(basename "$rb" .rb)
    desc=$(ruby_field "$rb" "desc")
    homepage=$(ruby_field "$rb" "homepage")

    version=$(ruby_field "$rb" "version")
    version=${version:+v$version}
    [[ -z "$version" ]] && version="—"

    printf "| [\`%s\`](%s) | %s | %s | \`brew install --cask qjoly/tap/%s\` |\n" \
      "$name" "$homepage" "$desc" "$version" "$name" >> "$OUT"
  done
fi

cat >> "$OUT" << 'FOOTER'

## Updating

Renovate bumps each `version`, then the checksums workflow refreshes the
`sha256` values and this README on the same pull request.
FOOTER

echo "README regenerated → $OUT"

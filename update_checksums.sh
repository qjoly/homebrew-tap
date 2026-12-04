#!/usr/bin/env bash
# Recompute every sha256 from its paired url, after Renovate bumped `version`.
# Formulae put url before sha256, casks the other way round.
set -euo pipefail

url_re='^[[:space:]]*url "([^"]+)"'
sha_re='^([[:space:]]*sha256 ")[^"]*"'

sha256_of() {
  curl -fsSL --retry 3 "$1" | sha256sum | cut -d' ' -f1
}

files=("$@")
[ ${#files[@]} -eq 0 ] && files=(Formula/*.rb Casks/*.rb)

for rb in "${files[@]}"; do
  [ -f "$rb" ] || continue
  version=$(sed -nE 's/^  version "([^"]+)"/\1/p' "$rb")
  lines=()
  while IFS= read -r line || [ -n "$line" ]; do lines+=("$line"); done < "$rb"
  url="" sha_idx=""
  for i in "${!lines[@]}"; do
    if [[ ${lines[i]} =~ $url_re ]]; then
      url=${BASH_REMATCH[1]//'#{version}'/$version}
    elif [[ ${lines[i]} =~ $sha_re ]]; then
      sha_idx=$i
    else
      continue
    fi
    [[ -n $url && -n $sha_idx ]] || continue
    sum=$(sha256_of "$url")
    # GitHub occasionally serves a different archive; only trust a stable hash.
    [ "$sum" = "$(sha256_of "$url")" ] || { echo "Unstable checksum for $url" >&2; exit 1; }
    [[ ${lines[sha_idx]} =~ $sha_re ]]
    lines[sha_idx]="${BASH_REMATCH[1]}${sum}\""
    url="" sha_idx=""
  done
  printf '%s\n' "${lines[@]}" > "$rb"
  echo "$rb: $version"
done

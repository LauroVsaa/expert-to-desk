#!/usr/bin/env bash
# Signs a release for the updater. Usage: expert-sign-update.sh VERSION FOLDER
# FOLDER holds eXpert-to-Desk.exe. EXPERT_SIGNING_KEY is the ed25519 private key, in PEM.
set -euo pipefail
version="$1"; folder="$2"
exe=eXpert-to-Desk.exe
source=src/update_metadata.rs
base="$(sed -n 's/^pub(crate) const DOWNLOAD_URL: &str = "\(.*\)";$/\1/p' src/expert.rs)"
key_id="$(sed -n 's/^    key_id: "\(.*\)",$/\1/p' "$source")"
fail() { echo "::error::$*" >&2; exit 1; }
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "invalid version: $version"
[ -n "$base" ] || fail "DOWNLOAD_URL not found in src/expert.rs"
[ -n "$key_id" ] || fail "no public key in $source"
[ -n "${EXPERT_SIGNING_KEY:-}" ] || fail "the EXPERT_SIGNING_KEY secret is missing"

umask 077
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
printf '%s\n' "$EXPERT_SIGNING_KEY" | tr -d '\r' > "$tmp/key.pem"
openssl pkey -in "$tmp/key.pem" -pubout -out "$tmp/pub.pem" 2>/dev/null || fail "EXPERT_SIGNING_KEY is not a valid key"

# A key other than the one in the program would make every client refuse the update.
ours="$(openssl pkey -in "$tmp/key.pem" -pubout -outform DER | tail -c 32 | od -An -v -tu1 | xargs)"
theirs="$(sed -n '/^    public_key: \[$/,/\]/p' "$source" | tr -dc '0-9 \n' | xargs)"
[ "$ours" = "$theirs" ] || fail "EXPERT_SIGNING_KEY does not match the public key in $source"

size="$(wc -c < "$folder/$exe" | tr -d ' ')"
sha="$(sha256sum < "$folder/$exe" | cut -d' ' -f1)"
printf '{"schema_version":1,"app":"rustdesk","package_id":"rustdesk","version":"%s","release_id":"v%s","published_at":"%s","signature_key_id":"%s","artifacts":[{"platform":"windows","arch":"x86_64","format":"exe","url":"%sv%s/%s","file_name":"%s","size":%s,"sha256":"%s"}]}' \
  "$version" "$version" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$key_id" "$base" "$version" "$exe" "$exe" "$size" "$sha" > "$folder/rustdesk-update.json"
{ printf 'RustDesk update metadata v1\n'; cat "$folder/rustdesk-update.json"; } > "$tmp/message"
openssl pkeyutl -sign -rawin -inkey "$tmp/key.pem" -in "$tmp/message" -out "$tmp/signature"
openssl pkeyutl -verify -rawin -pubin -inkey "$tmp/pub.pem" -in "$tmp/message" -sigfile "$tmp/signature" >/dev/null
printf '{"schema_version":1,"algorithm":"ed25519","key_id":"%s","signature":"%s"}' \
  "$key_id" "$(openssl base64 -A -in "$tmp/signature")" > "$folder/rustdesk-update.json.sig"
printf '{"url":"%sv%s"}' "$base" "$version" > "$folder/versao.json"
chmod 644 "$folder"/*.json "$folder"/*.sig
echo "Signed $exe $version"

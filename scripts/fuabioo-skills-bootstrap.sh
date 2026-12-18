#!/bin/sh
# Installs fuabioo-skills 0.2.0 on Linux x86_64, then runs its setup.
# Written by `xtask release` in Fuabioo/skills; edit it there.
#
# Fetch it by its release tag and check its sha256 (`xtask release` prints
# the exact lines as cloud-setup.sh):
#   d="$(mktemp -d)"; trap 'rm -rf "$d"' EXIT
#   curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/Fuabioo/homebrew-tap/fuabioo-skills-v0.2.0/scripts/fuabioo-skills-bootstrap.sh -o "$d/bootstrap.sh"
#   echo "<sha256>  $d/bootstrap.sh" | sha256sum -c -
#   FUABIOO_SKILLS_PASSPHRASE=... sh "$d/bootstrap.sh"                     # setup --claude
#   FUABIOO_SKILLS_PASSPHRASE=... sh "$d/bootstrap.sh" --skills --dir DIR  # other agents
#
# Root installs into /usr/local, anyone else into ~/.local. Every step fails
# closed: nothing is installed unless both downloads match their sha256 and
# the passphrase opens the payload.
set -eu

VERSION="0.2.0"
BIN_SHA256="0813803abde030d9263e720408b9397996332adfb5f108585719f3fa381df983"
PAYLOAD_SHA256="b458534368eec3c356835905eb07fc5291e0aa56b5e9cb5d354b192ce43d8a84"
BASE_URL="${FUABIOO_SKILLS_BASE_URL:-https://github.com/Fuabioo/homebrew-tap/releases/download/fuabioo-skills-v0.2.0}"

die() { echo "fuabioo-skills-bootstrap: $*" >&2; exit 1; }

[ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] || die "only Linux x86_64 is supported"
[ -n "${FUABIOO_SKILLS_PASSPHRASE:-}" ] || die "FUABIOO_SKILLS_PASSPHRASE is not set"
for cmd in curl sha256sum install mktemp; do
  command -v "$cmd" >/dev/null 2>&1 || die "missing $cmd"
done
if [ "$(id -u)" = 0 ]; then PREFIX=/usr/local; else PREFIX="${HOME:?HOME is not set}/.local"; fi

work="$(mktemp -d)" || die "mktemp failed"
trap 'rm -rf "$work"' EXIT INT TERM

fetch() {
  curl --proto '=https' --tlsv1.2 --fail --location --retry 3 --max-time 600 --silent --show-error \
    -o "$work/$1" "$BASE_URL/$1" || die "download of $1 failed"
  echo "$2  $work/$1" | sha256sum -c - >/dev/null 2>&1 || die "$1: sha256 does not match"
}
fetch fuabioo-skills-linux-x86_64 "$BIN_SHA256"
fetch payload-linux-x86_64.fsk "$PAYLOAD_SHA256"

# Prove the binary and the passphrase before anything is installed.
chmod 0755 "$work/fuabioo-skills-linux-x86_64"
[ "$("$work/fuabioo-skills-linux-x86_64" version)" = "fuabioo-skills $VERSION" ] || die "the downloaded binary is not $VERSION"
"$work/fuabioo-skills-linux-x86_64" payload verify "$work/payload-linux-x86_64.fsk" >/dev/null \
  || die "the passphrase does not open the payload; nothing was installed"

install -d "$PREFIX/bin" "$PREFIX/share/fuabioo-skills" || die "cannot create $PREFIX"
install -m 0755 "$work/fuabioo-skills-linux-x86_64" "$PREFIX/bin/fuabioo-skills" || die "cannot install the binary"
install -m 0644 "$work/payload-linux-x86_64.fsk" "$PREFIX/share/fuabioo-skills/payload.fsk" || die "cannot install the payload"
[ "$("$PREFIX/bin/fuabioo-skills" version)" = "fuabioo-skills $VERSION" ] || die "the installed binary is not $VERSION"

rm -rf "$work"
trap - EXIT INT TERM
[ $# -gt 0 ] || set -- --claude
exec "$PREFIX/bin/fuabioo-skills" setup --payload "$PREFIX/share/fuabioo-skills/payload.fsk" "$@"

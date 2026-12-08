#!/bin/sh
# gzip/test.sh — runs on the Solaris 7 VM after pkgadd of SSTgzip.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
GZIP=${SST_PREFIX}/bin/gzip
GUNZIP=${SST_PREFIX}/bin/gunzip

file "$GZIP" | grep -i sparc >/dev/null || exit 1
test -x "$GUNZIP" || exit 1

"$GZIP" --version

# Round-trip a known string to verify both halves work and produce the
# same bytes.  Important: this is what finalize.sh and svr4pkg.py rely
# on for compression=gz packages from level 2 onwards.
TMP=${TMPDIR:-/tmp}/gzip-test-$$
mkdir -p "$TMP"
echo "the quick brown fox jumps over the lazy dog" > "$TMP/source.txt"
cp "$TMP/source.txt" "$TMP/original"

$GZIP -9 "$TMP/source.txt"
[ -f "$TMP/source.txt.gz" ] || { echo "FAIL: gzip did not produce .gz"; rm -rf "$TMP"; exit 1; }

PATH=/usr/bin:/bin "$GUNZIP" "$TMP/source.txt.gz"
cmp "$TMP/source.txt" "$TMP/original"

rm -rf "$TMP"
echo "PASS: gzip round-trip"

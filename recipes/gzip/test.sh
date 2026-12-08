#!/bin/sh
# gzip/test.sh — runs on the Solaris 7 VM after pkgadd of SSTgzip.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
GZIP=${SST_PREFIX}/bin/gzip
GUNZIP=${SST_PREFIX}/bin/gunzip

for binary in "$GZIP" "$GUNZIP"; do
    [ -x "$binary" ] || { echo "FAIL: $binary not executable"; exit 1; }
    file "$binary" | grep -qi sparc \
        || { echo "FAIL: $binary not SPARC ELF: $(file $binary)"; exit 1; }
done

$GZIP --version | head -1

# Round-trip a known string to verify both halves work and produce the
# same bytes.  Important: this is what finalize.sh and svr4pkg.py rely
# on for compression=gz packages from level 2 onwards.
TMP=/var/tmp/gzip-test-$$
mkdir -p "$TMP"
echo "the quick brown fox jumps over the lazy dog" > "$TMP/source.txt"
ORIG_HASH=$(cksum < "$TMP/source.txt" | awk '{print $1}')

$GZIP -9 "$TMP/source.txt"
[ -f "$TMP/source.txt.gz" ] || { echo "FAIL: gzip did not produce .gz"; rm -rf "$TMP"; exit 1; }

$GUNZIP "$TMP/source.txt.gz"
NEW_HASH=$(cksum < "$TMP/source.txt" | awk '{print $1}')

[ "$ORIG_HASH" = "$NEW_HASH" ] \
    || { echo "FAIL: gzip→gunzip round-trip mismatch ($ORIG_HASH vs $NEW_HASH)"; rm -rf "$TMP"; exit 1; }

rm -rf "$TMP"
echo "PASS: gzip round-trip"

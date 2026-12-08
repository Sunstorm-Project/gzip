PKG_CODE="SSTgzip"
VERSION="1.15"
URL="https://ftpmirror.gnu.org/gnu/gzip/gzip-1.15.tar.xz"
SHA256="9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48"

build_gzip() {
    banner "Building: gzip ${VERSION}"
    local dest="${STAGING}/gzip"
    rm -rf "$dest" "${WORK}/gzip-${VERSION}"

    download "${URL}" "${SOURCES}/gzip-${VERSION}.tar.xz" || return 1
    verify_sha256 "${SOURCES}/gzip-${VERSION}.tar.xz" "${SHA256}" || return 1
    cd "$WORK" && tar xf "${SOURCES}/gzip-${VERSION}.tar.xz"

    # The upstream generator substitutes the build host shell into each
    # wrapper. Select Solaris ksh and find the matching packaged utilities.
    local wrapper
    for wrapper in gunzip gzexe zcat zcmp zdiff zegrep zfgrep zforce zgrep zmore znew; do
        local template="${WORK}/gzip-${VERSION}/${wrapper}.in"
        grep -qx '#!/bin/sh' "$template" || die "unexpected shell in $wrapper"
        {
            printf '#!/bin/ksh\nPATH="%s/bin${PATH:+:$PATH}"\nexport PATH\n' "$PREFIX"
            tail -n +2 "$template"
        } > "$template.sst"
        mv "$template.sst" "$template"
    done

    std_cross_build gzip "${WORK}/gzip-${VERSION}" "$dest" \
        --disable-nls

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/gzip"
}

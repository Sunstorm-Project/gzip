PKG_CODE="SSTgzip"
VERSION="1.14"
URL="https://ftpmirror.gnu.org/gnu/gzip/gzip-1.14.tar.xz"
SHA256=""

build_gzip() {
    banner "Building: gzip ${VERSION}"
    local dest="${STAGING}/gzip"
    rm -rf "$dest" "${WORK}/gzip-${VERSION}"

    download "${URL}" "${SOURCES}/gzip-${VERSION}.tar.xz"
    cd "$WORK" && tar xf "${SOURCES}/gzip-${VERSION}.tar.xz"

    std_cross_build gzip "${WORK}/gzip-${VERSION}" "$dest" \
        --disable-nls

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/gzip"
}

#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
export LC_ALL=C
root="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
name=fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz
get() {
    if [[ -n "${CACHE_DIR:-}" ]]; then
        cp "$CACHE_DIR/$1" "$1"
    else
        curl -q --proto '=https' --proto-redir '=https' -fLsS --retry 2 "$2" -o "$1"
    fi
    echo "$3  $1" | sha256sum -c -
}
get base.tgz https://raw.githubusercontent.com/hq450/fancyss/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2/packages/fancyss_arm_lite.tar.gz 204b4ad4a815ac108a6ef152175333781907f4e64fe63350a7a777aaac9313db
get c.txz https://github.com/stunnel/static-curl/releases/download/8.24.0/curl-linux-armv5-musl-8.24.0.tar.xz cfb9007ebecd8d3240ce042d7f1d3e0e92092754edd847c5f1d91583d58b4d53
tar xzf base.tgz
tar xJf c.txz curl
echo 'ddc51f05e6a4b9e81e55bedb09d6b2033e95720f71b5896c29895281bf1f3e82  curl' | sha256sum -c -
install -m755 curl shadowsocks/bin/curl-fancyss
(
    cd shadowsocks
    patch --batch --fuzz=0 -p1 < "$root/r1.patch"
    sh -n install.sh
    sh -n ss/ss_shunt_engine.sh
    awk -F '\t' '!/^#/ {print $4 "  " $1}' .size_manifest | md5sum -c --quiet -
)
tar --format=ustar --owner=0 --group=0 --mtime=@0 --sort=name -cf - shadowsocks | gzip -n -6 > "$name"
echo "986eb80051561a1341c737d77de8c53f8abf4985792f0b7e872c44ee66e11acc  $name" | sha256sum -c -
cp "$name" "$root/"

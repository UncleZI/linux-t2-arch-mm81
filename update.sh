#!/bin/bash
# (c) 2022 Orlando Chamberlain
# (c) 2026 Ivan Zhaldak

set -euo pipefail

ARCH_VER=$(curl -fsSL "https://archlinux.org/packages/core/x86_64/linux/json/" | \
  python -c "import sys, json; print(json.load(sys.stdin)['pkgver'])")

if [[ -z "$ARCH_VER" ]]; then
        echo "Error: Failed to fetch Arch Linux kernel version."
        exit 1
fi

VER=$ARCH_VER
OLD_VER=$(grep "^pkgver=" PKGBUILD | cut -d= -f2-)
OLD_PKGREL=$(grep "^pkgrel=" PKGBUILD | cut -d= -f2-)
SERIES=$(echo "$VER" | cut -d. -f1,2)
T2_PATCH_HASH=$(git ls-remote https://github.com/t2linux/linux-t2-patches.git "refs/heads/$SERIES" | cut -d$'\t' -f1)
if [ -z "$T2_PATCH_HASH" ]; then
        T2_PATCH_HASH=$(git ls-remote https://github.com/t2linux/linux-t2-patches.git refs/heads/main | cut -d$'\t' -f1)
fi
OLD_T2_PATCH_HASH=$(grep "^T2_PATCH_HASH=" PKGBUILD | cut -d= -f2-)

if [ "$OLD_VER" == "$VER" ]; then
        if [ "$OLD_T2_PATCH_HASH" == "$T2_PATCH_HASH" ]; then
                echo "Up to date ($VER)."
                exit 0
        else
                echo "Kernel version is unchanged, but T2 patches have updates. Bumping pkgrel."
                NEW_PKGREL=$((OLD_PKGREL + 1))
                sed -i "s/^T2_PATCH_HASH=.*/T2_PATCH_HASH=$T2_PATCH_HASH/" PKGBUILD
                sed -i "s/^pkgrel=.*/pkgrel=$NEW_PKGREL/" PKGBUILD
                updpkgsums
                exit 0
        fi
fi

echo "Updating kernel from $OLD_VER to $VER..."
sed -i "s/^T2_PATCH_HASH=.*/T2_PATCH_HASH=$T2_PATCH_HASH/" PKGBUILD
sed -i "s/^pkgrel=.*/pkgrel=1/" PKGBUILD
sed -i "s/^pkgver=.*/pkgver=$VER/" PKGBUILD

updpkgsums

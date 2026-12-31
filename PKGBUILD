# Maintainer: UncleZI
# Previous Maintainers: Noa Himesaka, Redecorating
# Contributors: There are many, see `grep -h "From:" *.patch|sort|uniq -c`.
#               Additionally, MrARM and Ronald Tschalär wrote apple-bce and
#               apple-ibridge drivers, respectively.
#
# Custom build for Mac Mini 2018 (macmini8,1).
# Uses a trimmed config from localmodconfig, with T2-critical modules
# re-enabled manually (T2BCE_*, BT_HCIBCM4377, macsmc_hwmon).

pkgbase=linux-t2-mm81
pkgver=7.3.11.arch1
pkgrel=2
pkgdesc='Linux kernel for T2 Mac Mini 2018 (macmini8,1)'
url='https://github.com/archlinux/linux'
arch=(
  x86_64
)
license=(GPL-2.0-only)

makedepends=(
  bc binutils cpio gettext git glibc libelf libgcc openssl pahole perl
  python rust rust-bindgen rust-src tar xxhash xz zlib zstd
)

options=(
  !debug
  !strip
)
_srcname=linux-${pkgver%.*}
_srctag=v${pkgver%.*}-${pkgver##*.}
T2_PATCH_HASH=eebdce56615f4e5644cb18fb0bee8a01291b0b36
source=(
  https://cdn.kernel.org/pub/linux/kernel/v${pkgver%%.*}.x/${_srcname}.tar.{xz,sign}
  $url/releases/download/$_srctag/linux-$_srctag.patch.zst{,.sig}
  patches::git+https://github.com/t2linux/linux-t2-patches#commit=${T2_PATCH_HASH}
)
source_x86_64=(config.x86_64)
validpgpkeys=(
  ABAF11C65A2970B130ABE3C479BE3E4300411886  # Linus Torvalds
  647F28654894E3BD457199BE38DBBDC86092693E  # Greg Kroah-Hartman
  83BC8889351B5DEBBB68416EB8AC08600F108CDF  # Jan Alexander Steffens (heftig)
)
sha256sums=('8113b22d40f3b971283e134e5c666b3ad7f3874d9c1e9bbc0356ca3ff6cfc65e'
            'SKIP'
            '14785d889ab2fca72ad3ecb28ea4b6ffb8bce42f9b7bc58a4d6b27c245c98887'
            'SKIP'
            'a3f85ffa7b9d535ad43fa243f7e8bcde8e85d33cc9f20888196fd66c9841001b')
sha256sums_x86_64=('cb740ff2caee191154cac2b6a098d097d210d2747d5b6e4dc6f775e6b41c5141')
b2sums=('6fa6e6d31484c33c51e5c3f3952231c9255efacf1e7bbc13dce380eb58f149b1be93a106b5aef7a98c1e7c9393f0b70631028a0118cf4c57d9636d0f22d26e7a'
        'SKIP'
        '35da2aadc36735e5895efeaecd5c34ae43c22e27a102613217f4ca323c0c00f2d5eb8b45ea27456596a43bfa9ef6611eefb4c54c8c5eb5004b81d6359df517ee'
        'SKIP'
        'ddb1b1213f6185af0dcc557eff3fa3ae35933eb3defec07958a3650bbb80b6c671b266a5a4251af8a2791fa458401d011692ecc18fa6930c0cdc7171872f418d')
b2sums_x86_64=('e73c43c905cc142669f8c24a1dfe1b6be09b637e7020db7e78768c431646a95294bdd5adc92c642f4d353d436791a5501e85a26df6e99f0ce06f4b3e6d215486')

export KBUILD_BUILD_TIMESTAMP="$(date -Ru${SOURCE_DATE_EPOCH:+d @$SOURCE_DATE_EPOCH})"

prepare() {
  cd $_srcname

  echo "Setting version..."
  echo "-t2-mm81" > localversion.10-codename
  echo "-$pkgrel" > localversion.20-pkgrel

  t2linux_patches=$(ls $srcdir/patches | grep -e \.patch$)
  cp $srcdir/patches/*.patch $srcdir/
  local src
  for src in "${source[@]}" $t2linux_patches; do
    src="${src%%::*}"
    src="${src##*/}"
    src="${src%.zst}"
    [[ $src = *.patch ]] || continue
    [[ $src = [45][0-9][0-9][0-9]-*.patch ]] && continue
    if patch -Np1 --dry-run -R < "../$src" >/dev/null 2>&1; then
      echo "Skipping already applied patch ${src##*/}..."
      continue
    fi
    if [[ $src = 3001-treewide-Add-backend-for-macsmc.patch ]]; then
      patch -Np1 < "../$src" || true
      if [[ -f drivers/soc/apple/macsmc-rtkit.c.rej ]]; then
        python3 -c '
import re, sys
p = "drivers/soc/apple/macsmc-rtkit.c"
s = open(p).read()
pat = re.compile(
    r"static void apple_smc_rtkit_shutdown\(void \*data\)\n"
    r"\{\n"
    r"\tstruct apple_smc \*smc = data;\n\n"
    r"\t/\* Shut down SMC firmware, if it'\''s not completely wedged \*/\n"
    r"\tif \(apple_rtkit_is_running\(smc->rtk\)\)\n"
    r"\t\tapple_rtkit_quiesce\(smc->rtk\);\n"
    r"\}\n\n"
    r"static void apple_smc_disable_notifications\(void \*data\)\n"
    r"\{\n"
    r"\tstruct apple_smc \*smc = data;\n\n"
    r"\tapple_smc_write_flag\(smc, SMC_KEY\(NTAP\), false\);\n"
    r"\}\n\n"
    r"static int apple_smc_probe\(struct platform_device \*pdev\)\n"
    r"\{\n"
    r"\tstruct device \*dev = &pdev->dev;\n"
    r"\tstruct apple_smc \*smc;\n"
    r"\t__be32 count;\n"
    r"\tint ret;\n\n"
    r"(\tsmc = devm_kzalloc[^\n]+\n)"
    r"\tif \(!smc\)\n"
    r"\t\treturn -ENOMEM;\n\n"
    r"\tmutex_init\(&smc->mutex\);\n"
)
repl = (
    "static void apple_smc_rtkit_shutdown(void *data)\n"
    "{\n"
    "\tstruct apple_smc_rtkit *smc = data;\n\n"
    "\t/* Shut down SMC firmware, if it'\''s not completely wedged */\n"
    "\tif (apple_rtkit_is_running(smc->rtk))\n"
    "\t\tapple_rtkit_quiesce(smc->rtk);\n"
    "}\n\n"
    "static int apple_smc_rtkit_probe(struct platform_device *pdev)\n"
    "{\n"
    "\tstruct device *dev = &pdev->dev;\n"
    "\tstruct apple_smc_rtkit *smc;\n"
    "\tconst u8 flag = 1;\n"
    "\tint ret;\n\n"
    r"\1"
    "\tif (!smc)\n"
    "\t\treturn -ENOMEM;\n\n"
)
new_s, n = pat.subn(repl, s, count=1)
if n != 1:
    sys.exit("Failed to apply fallback hunk 14 to macsmc-rtkit.c")
open(p, "w").write(new_s)
'
        rm -f drivers/soc/apple/macsmc-rtkit.c.rej
      fi
      continue
    fi
    echo "Applying patch ${src##*/}..."
    patch -Np1 < "../$src"
  done

  echo "Setting config..."
  cp ../config.$CARCH .config
  cat $srcdir/patches/extra_config >> .config
  ./scripts/config --disable DRM_APPLETBDRM \
                 --disable HID_APPLETB_BL \
                 --disable HID_APPLETB_KBD \
                 --disable LEDS_MACSMC \
                 --disable DRM_XE \
                 --disable KVM_AMD \
                 --disable MACSMC_POWER \
                 --disable ACPI_BATTERY \
                 --disable ACPI_DOCK \
                 --disable AMD_IOMMU \
                 --disable APPLE_GMUX \
                 --disable DEBUG_INFO_DWARF5 \
                 --enable DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT
  make olddefconfig
  diff -u ../config.$CARCH .config || :

  make -s kernelrelease > version
  echo "Prepared $pkgbase version $(<version)"
}

build() {
  cd $_srcname
  make all
  make -C tools/bpf/bpftool vmlinux.h feature-clang-bpf-co-re=1
}

_package() {
  pkgdesc="The $pkgdesc kernel and modules"
  depends=(
    coreutils
    initramfs
    kmod
  )
  optdepends=(
    "$pkgbase-headers: headers and scripts for building modules"
    'linux-firmware: firmware images needed for some devices'
    'scx-scheds: to use sched-ext schedulers'
    'wireless-regdb: to set the correct wireless channels of your country'
  )
  provides=(
    KSMBD-MODULE
    NTSYNC-MODULE
    VIRTUALBOX-GUEST-MODULES
    WIREGUARD-MODULE
    linux
  )
  conflicts=(
    apple-gmux-t2-dkms-git
    linux-t2
  )
  replaces=(
    apple-gmux-t2-dkms-git
    virtualbox-guest-modules-arch
    wireguard-arch
    linux-t2
  )

  cd $_srcname
  local modulesdir="$pkgdir/usr/lib/modules/$(<version)"

  echo "Installing boot image..."
  install -Dm644 "$(make -s image_name)" "$modulesdir/vmlinuz"
  echo "$pkgbase" | install -Dm644 /dev/stdin "$modulesdir/pkgbase"

  echo "Installing modules..."
  ZSTD_CLEVEL=19 make INSTALL_MOD_PATH="$pkgdir/usr" INSTALL_MOD_STRIP=1 \
    DEPMOD=/doesnt/exist modules_install

  rm "$modulesdir"/build
}

_package-headers() {
  pkgdesc="Headers and scripts for building modules for the $pkgdesc kernel"
  depends=(
    binutils glibc libelf libgcc openssl pahole xxhash zlib zstd
  )
  provides=(
    LINUX-HEADERS
    linux-headers
  )
  conflicts=(
    linux-t2-headers
    linux-headers
  )
  replaces=(
    linux-t2-headers
  )

  cd $_srcname
  local builddir="$pkgdir/usr/lib/modules/$(<version)/build"

  local karch
  case $CARCH in
    x86_64) karch=x86 ;;
    *) echo "Unknown CARCH $CARCH"; exit 1 ;;
  esac

  echo "Installing build files..."
  install -Dt "$builddir" -m644 .config Makefile Module.symvers System.map \
    localversion.* version vmlinux tools/bpf/bpftool/vmlinux.h
  install -Dt "$builddir/kernel" -m644 kernel/Makefile
  install -Dt "$builddir/arch/$karch" -m644 arch/$karch/Makefile
  cp -t "$builddir" -a scripts
  ln -srt "$builddir" "$builddir/scripts/gdb/vmlinux-gdb.py"

  if [[ $(scripts/config -s CONFIG_HAVE_STACK_VALIDATION) = y ]]; then
    install -Dt "$builddir/tools/objtool" tools/objtool/objtool
  fi

  if [[ $(scripts/config -s CONFIG_DEBUG_INFO_BTF_MODULES) = y ]]; then
    install -Dt "$builddir/tools/bpf/resolve_btfids" tools/bpf/resolve_btfids/resolve_btfids
  fi

  echo "Installing headers..."
  cp -t "$builddir" -a include
  cp -t "$builddir/arch/$karch" -a arch/$karch/include
  install -Dt "$builddir/arch/$karch/kernel" -m644 arch/$karch/kernel/asm-offsets.s

  install -Dt "$builddir/drivers/md" -m644 drivers/md/*.h
  install -Dt "$builddir/net/mac80211" -m644 net/mac80211/*.h
  install -Dt "$builddir/drivers/media/i2c" -m644 drivers/media/i2c/msp3400-driver.h
  install -Dt "$builddir/drivers/media/usb/dvb-usb" -m644 drivers/media/usb/dvb-usb/*.h
  install -Dt "$builddir/drivers/media/dvb-frontends" -m644 drivers/media/dvb-frontends/*.h
  install -Dt "$builddir/drivers/media/tuners" -m644 drivers/media/tuners/*.h
  install -Dt "$builddir/drivers/iio/common/hid-sensors" -m644 drivers/iio/common/hid-sensors/*.h

  echo "Installing KConfig files..."
  find . -name 'Kconfig*' -exec install -Dm644 {} "$builddir/{}" \;

  if [[ $(scripts/config -s CONFIG_RUST) = y ]]; then
    echo "Installing Rust files..."
    install -Dt "$builddir/rust" -m644 rust/*.rmeta
    install -Dt "$builddir/rust" rust/*.so
  fi

  echo "Installing unstripped VDSO..."
  make INSTALL_MOD_PATH="$pkgdir/usr" vdso_install link=

  echo "Removing unneeded architectures..."
  local arch
  for arch in "$builddir"/arch/*/; do
    [[ $arch = */$karch/ ]] && continue
    rm -r "$arch"
  done

  echo "Removing documentation..."
  rm -r "$builddir/Documentation"

  echo "Removing broken symlinks..."
  find -L "$builddir" -type l -printf 'Removing %P\n' -delete

  echo "Removing loose objects..."
  find "$builddir" -type f -name '*.o' -printf 'Removing %P\n' -delete

  echo "Stripping build tools..."
  local file
  while read -rd '' file; do
    case "$(file -Sib "$file")" in
      application/x-sharedlib\;*)      strip -v $STRIP_SHARED "$file" ;;
      application/x-archive\;*)        strip -v $STRIP_STATIC "$file" ;;
      application/x-executable\;*)     strip -v $STRIP_BINARIES "$file" ;;
      application/x-pie-executable\;*) strip -v $STRIP_SHARED "$file" ;;
    esac
  done < <(find "$builddir" -type f -perm -u+x ! -name vmlinux -print0)

  echo "Stripping vmlinux..."
  strip -v $STRIP_STATIC "$builddir/vmlinux"

  echo "Adding symlink..."
  mkdir -p "$pkgdir/usr/src"
  ln -sr "$builddir" "$pkgdir/usr/src/$pkgbase"
}

pkgname=(
  "$pkgbase"
  "$pkgbase-headers"
)
for _p in "${pkgname[@]}"; do
  eval "package_$_p() {
    $(declare -f "_package${_p#$pkgbase}")
    _package${_p#$pkgbase}
  }"
done

# vim:set ts=8 sts=2 sw=2 et:

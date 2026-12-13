#!/bin/sh
# Puts the titan device and kernel packages into a pmaports clone.
#   prepare-aports.sh <pmaports-dir> <repo-dir>
# - device-qcom-msm8226: from this repo (no longer in pmaports)
# - linux-postmarketos-qcom-msm8226: APKBUILD + config from this repo
#   (pmaports still has 6.9.1 there; ours is v6.16.12-msm8226-u2 with
#   the titan device tree), plus any kernel/*.patch in this folder
# Nothing here contains vendor files.
set -eu
PMA="$1"; REPO="$2"; DEV="$REPO/devices/motorola-titan"

rm -rf "$PMA/device/testing/device-qcom-msm8226"
cp -r "$DEV/device-qcom-msm8226" "$PMA/device/testing/device-qcom-msm8226"

KDIR="$PMA/device/testing/linux-postmarketos-qcom-msm8226"
cp "$DEV/kernel/APKBUILD" "$KDIR/APKBUILD"
cp "$DEV/kernel/config-postmarketos-qcom-msm8226.armv7" "$KDIR/"

PATCHES=""
for p in "$DEV"/kernel/*.patch; do
	[ -f "$p" ] || continue
	cp "$p" "$KDIR/"
	PATCHES="$PATCHES $(basename "$p")"
done
if [ -n "$PATCHES" ]; then
	python3 - "$KDIR/APKBUILD" $PATCHES <<'PY'
import re, sys, hashlib, os
a, patches = sys.argv[1], sys.argv[2:]
t = open(a).read()
names = ''.join('\t%s\n' % p for p in patches)
t = re.sub(r'(config-\$_flavor\.\$arch\n)', lambda m: m.group(1) + names, t, count=1)
sums = ''.join('%s  %s\n' % (hashlib.sha512(open(os.path.join(os.path.dirname(a), p), 'rb').read()).hexdigest(), p) for p in patches)
t = re.sub(r'(sha512sums="\n)', lambda m: m.group(1) + sums, t, count=1)
open(a, 'w').write(t)
PY
fi
echo "prepared: qcom-msm8226 device + kernel in $PMA/device/testing"

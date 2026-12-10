#!/bin/bash
# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: Apache-2.0
#
# Copies the parts that scripts/build.sh built into overlay/, with the vendor image's VINTF
# manifest (task HAL at 1.1, which the display driver and the task service need), and writes
# overlay.cfg with the images' build times from SOURCE.
#
#   scripts/update.sh <tree> <the vendor image's manifest.xml>
#
# The manifest is /vendor/etc/vintf/manifest.xml of the vendor image in SOURCE, for example
# /var/lib/waydroid/rootfs/vendor/etc/vintf/manifest.xml while Android runs without the
# overlay. Update SOURCE first when the images change.

set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tree=${1:?usage: update.sh <tree> <manifest.xml>}
manifest=${2:?usage: update.sh <tree> <manifest.xml>}
# shellcheck source=../SOURCE
. "$here/SOURCE"
out=$tree/out/target/product/waydroid_arm64
o=$here/overlay

install -D -m 755 "$out/vendor/lib64/hw/hwcomposer.waydroid.so" "$o/vendor/lib64/hw/hwcomposer.waydroid.so"
install -D -m 755 "$out/vendor/lib64/vendor.waydroid.task@1.1.so" "$o/vendor/lib64/vendor.waydroid.task@1.1.so"
install -D -m 755 "$out/system/system_ext/lib64/vendor.waydroid.task@1.1.so" "$o/system/system_ext/lib64/vendor.waydroid.task@1.1.so"
install -D -m 755 "$out/system/bin/hw/vendor.waydroid.task@1.0-service" "$o/system/bin/hw/vendor.waydroid.task@1.0-service"
install -D -m 644 "$out/system/etc/init/vendor.waydroid.task@1.0-service.rc" "$o/system/etc/init/vendor.waydroid.task@1.0-service.rc"
install -D -m 644 "$out/system/framework/org.lineageos.platform.jar" "$o/system/framework/org.lineageos.platform.jar"

mkdir -p "$o/vendor/etc/vintf"
python3 - "$manifest" "$o/vendor/etc/vintf/manifest.xml" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
entry = re.compile(r"(<name>vendor\.waydroid\.task</name>.*?</hal>)", re.S)
m = entry.search(s)
if not m:
    sys.exit("no vendor.waydroid.task entry in " + sys.argv[1])
new = m.group(1).replace("<version>1.0</version>", "<version>1.1</version>") \
                .replace("@1.0::IWaydroidTask", "@1.1::IWaydroidTask")
open(sys.argv[2], "w").write(s[:m.start(1)] + new + s[m.end(1):])
PY

cat > "$here/overlay.cfg" <<CFG
# The images this overlay was built for: their build times (ro.*.build.date.utc),
# as waydroid.cfg has them
[images]
system_datetime = $SYSTEM_DATETIME
vendor_datetime = $VENDOR_DATETIME
CFG

(cd "$here" && git status --short overlay overlay.cfg)

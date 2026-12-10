#!/bin/bash
# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: Apache-2.0
#
# Builds the Android parts of overlay/ in a tree that scripts/setup-tree.sh set up.
#
#   scripts/build.sh <tree>
#
# Then scripts/update.sh copies them here.

set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tree=${1:?usage: build.sh <tree>}
# shellcheck source=../SOURCE
. "$here/SOURCE"

cd "$tree" || exit 1
[ -e .overlay-setup-done ] || { echo "$tree is not set up: scripts/setup-tree.sh $tree"; exit 1; }
# shellcheck disable=SC1091
source build/envsetup.sh >/dev/null
lunch "$LUNCH_TARGET" || exit 1
m hwcomposer.waydroid vendor.waydroid.task@1.0-service vendor.waydroid.task@1.1 \
	vendor.waydroid.task@1.1.vendor org.lineageos.platform

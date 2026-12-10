#!/bin/bash
# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: Apache-2.0
#
# Sets up the tree that builds overlay/: LineageOS 20 with Waydroid's projects, synced
# shallow, on the sources of the images (SOURCE), with Waydroid's patches and this repo's.
#
#   scripts/setup-tree.sh <tree>
#
# <tree> is a new or empty directory; the sync downloads about 100 GB. Needs repo, git-lfs,
# curl and LineageOS's build dependencies. A later "repo sync" undoes the pins and patches.

set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tree=${1:?usage: setup-tree.sh <tree>}
# shellcheck source=../SOURCE
. "$here/SOURCE"

mkdir -p "$tree"
cd "$tree"
if [ -e .overlay-setup-done ]; then
	echo "$tree was set up on $(cat .overlay-setup-done); nothing to do"
	exit 0
fi

if [ ! -d .repo ]; then
	repo init -u https://github.com/LineageOS/android.git -b "$LINEAGE_BRANCH" \
		--depth=1 --git-lfs --no-clone-bundle
	mkdir -p .repo/local_manifests
	for f in 00-remotes.xml 01-removes.xml 02-waydroid.xml; do
		curl -fsSL -o ".repo/local_manifests/$f" \
			"https://raw.githubusercontent.com/waydroid/android_vendor_waydroid/$VENDOR_WAYDROID/manifest_scripts/manifests-33/$f"
	done
fi
repo sync -c -j8 --no-tags --no-clone-bundle --optimized-fetch --force-sync --fail-fast

pin() {   # pin <path> <commit>: fetched by its id if the shallow clone lacks it
	local p=$1 c=$2 r
	r=$(git -C "$p" remote | head -1)
	git -C "$p" cat-file -e "$c^{commit}" 2>/dev/null || git -C "$p" fetch -q --depth=1 "$r" "$c"
	git -C "$p" checkout -q --detach "$c"
	echo "$p: $(git -C "$p" log -1 --format='%h %cs %s' | cut -c1-90)"
}
pin vendor/extra "$VENDOR_WAYDROID"
pin hardware/waydroid "$HARDWARE_WAYDROID"
pin lineage-sdk "$LINEAGE_SDK"

set +u
# shellcheck disable=SC1091
source build/envsetup.sh >/dev/null
apply-waydroid-patches
set -u

git -C hardware/waydroid am -q --committer-date-is-author-date "$here"/patches/hardware-waydroid/*.patch
git -C lineage-sdk am -q --committer-date-is-author-date "$here"/patches/lineage-sdk/*.patch

date '+%F %T' > .overlay-setup-done
echo "$tree is set up: scripts/build.sh $tree"

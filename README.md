# Android parts for Waydroid on the Sony Xperia 10 VI

Builds of Android parts that Waydroid's images do not have, for the Sailfish
OS port for the Sony Xperia 10 VI. The port's Waydroid mounts them over the
images from `/usr/share/waydroid-extra/overlay`, below the user's own overlay,
and only while the installed images are the ones they were built for: the
build times in `overlay.cfg` are those in `waydroid.cfg`. An update to newer
images therefore never runs these parts on them; they need a new build.

| Part | |
|---|---|
| `vendor/lib64/hw/hwcomposer.waydroid.so` | Android's display driver. On a compositor with lipstick's `alien_manager`, every Android app is a window of its own, with Android in its phone mode (waydroid-runner starts Android that way). Elsewhere it works as Waydroid's own. |
| `vendor/lib64/`, `system/system_ext/lib64/vendor.waydroid.task@1.1.so`, `system/bin/hw/vendor.waydroid.task@1.0-service` and its `.rc` | The task HAL at version 1.1 (resizing tasks, bringing them to the front, telling whether a task still exists), which the display driver uses |
| `vendor/etc/vintf/manifest.xml` | The vendor image's VINTF manifest, with the task HAL at 1.1 |
| `vendor/etc/permissions/sailfish-alien-windows.xml` | No picture-in-picture: Sailfish OS has no such window |
| `system/framework/org.lineageos.platform.jar` | LineageOS's platform library with three changes: apps opened from Sailfish OS return to Android's home on Back at their first screen, notifications reach Sailfish OS as Android shows them (a conversation's messages, long texts, lines), and the task HAL learns whether Android still offers a way back to a task it does not draw (its recent apps show it), so that the package installer's windows close once it finished or another app came over it |

Replacing `org.lineageos.platform.jar` makes Android's runtime set aside the
precompiled code of that jar and of the system server's jars loaded after it,
whose records name the jar's checksum. Those run from their bytecode.

## Building

`SOURCE` names the images and every commit. In a tree for LineageOS 20 with
Waydroid's projects:

    scripts/setup-tree.sh <tree>     # sync (about 100 GB), pin, patch
    scripts/build.sh <tree>
    scripts/update.sh <tree> <the vendor image's manifest.xml>

`patches/hardware-waydroid` and `patches/lineage-sdk` hold the changes to
Waydroid's display driver and task HAL and to LineageOS's platform
library. The display driver's and the task HAL's are also the branch
`pdx246-alien` of [sailfishos-sony-pdx246/android_hardware_waydroid](https://github.com/sailfishos-sony-pdx246/android_hardware_waydroid).
With unchanged sources the built display driver equals the image's in
every loaded section; only its build ID differs.

## Credits

The changes in `patches/` come from the Sailfish OS port for the Nothing
Phone (3a): [sfosasteroids/android_hardware_waydroid](https://github.com/sfosasteroids/android_hardware_waydroid)
(branch `sailfish-alien`) and its overlay's lineage-sdk patches;
`patches/hardware-waydroid` from 0022 on and `patches/lineage-sdk` from
0003 on are this port's. The parts are built from source here.

## License

Apache-2.0, as the sources of the parts (`LICENSE`). The display driver
also contains code from wayland, wayland-protocols, libffi and libxkbcommon
(MIT) and code generated from two protocol descriptions
(HPND-sell-variant), linked statically: `NOTICE` has their notices.

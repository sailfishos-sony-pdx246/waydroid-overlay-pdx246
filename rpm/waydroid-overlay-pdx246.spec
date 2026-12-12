# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: Apache-2.0

Name:       waydroid-overlay-pdx246
Version:    0.1.3
Release:    1
Summary:    Android parts for Waydroid's images: a window per Android app
# The display driver includes MIT and HPND-sell-variant code (NOTICE)
License:    Apache-2.0 AND MIT AND HPND-sell-variant
URL:        https://github.com/sailfishos-sony-pdx246/waydroid-overlay-pdx246
Source0:    %{name}-%{version}.tar.bz2
ExclusiveArch: aarch64
# Waydroid mounts /usr/share/waydroid-extra/overlay over its images, only
# for the images that overlay.cfg names
Requires:   waydroid >= 1.6.3-15
# Android (bionic) binaries: no dependencies to find, nothing to strip
AutoReqProv: no
%global __os_install_post %{nil}
%global debug_package %{nil}

%description
Android parts for Waydroid's LineageOS 20 images that the port's download
channel installs, built from source (SOURCE lists every commit), which
Waydroid mounts over the images while they are the ones the parts were
built for:
- hwcomposer.waydroid, Android's display driver: every Android app is a
  window of its own through lipstick's alien_manager, with Android in its
  phone mode (waydroid-runner 0.13.0 starts Android that way).
- vendor.waydroid.task@1.1 and its service, which the display driver uses,
  and the vendor image's VINTF manifest with the task HAL at 1.1.
- no picture-in-picture for Android's apps.
- org.lineageos.platform.jar: apps opened from Sailfish OS return to
  Android's home on Back at their first screen, notifications reach
  Sailfish OS as Android shows them (messages, long texts, lines), and
  the task HAL learns whether Android still offers a way back to a task
  it does not draw, so that the package installer's windows close once
  it finished or another app came over it.
A running Android keeps the parts it started with until its next start.

%prep
%setup -q -n %{name}-%{version}

%build

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_datadir}/waydroid-extra
cp -a overlay %{buildroot}%{_datadir}/waydroid-extra/overlay
install -m 644 overlay.cfg %{buildroot}%{_datadir}/waydroid-extra/overlay.cfg

%files
%defattr(-,root,root,-)
%license LICENSE NOTICE
%{_datadir}/waydroid-extra/overlay
%{_datadir}/waydroid-extra/overlay.cfg

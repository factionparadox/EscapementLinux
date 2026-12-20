# Packages from beyond Artix

Written 20 December 2026 by tools/artix2star.

| Repository | Packages | Artix has its own | Left out | Written |
|---|---|---|---|---|
| arch-core | 300 | 290 | 8 | 2 |
| arch-extra | 15325 | 7853 | 3 | 7469 |
| multilib | 184 | 167 | 0 | 17 |
| chaotic-aur | 3268 | 150 | 67 | 3051 |

## Left out of arch-core

- `dbus-broker-units`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `dbus-daemon-units`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `dbus-units`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-resolvconf`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-sysvcompat`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-tests`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-ukify`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)

## Left out of arch-extra

- `systemd-bootchart`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-lsp`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-ui`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)

## Left out of chaotic-aur

- `ascii-draw`: needs `python-pyfiglet`, which nothing here provides
- `bcompare-kde5`: needs `kinit5`, which nothing here provides
- `freeipa-client`: needs `authselect`, which nothing here provides
- `lib32-sdl2_image`: needs `lib32-sdl2`, which nothing here provides
- `linux-cachyos`: a kernel, or a kernel's headers
- `linux-cachyos-bore`: a kernel, or a kernel's headers
- `linux-cachyos-bore-headers`: a kernel, or a kernel's headers
- `linux-cachyos-headers`: a kernel, or a kernel's headers
- `linux-cachyos-lts`: a kernel, or a kernel's headers
- `linux-cachyos-lts-headers`: a kernel, or a kernel's headers
- `linux-cachyos-rc`: a kernel, or a kernel's headers
- `linux-cachyos-rc-headers`: a kernel, or a kernel's headers
- `linux-cjktty`: a kernel, or a kernel's headers
- `linux-cjktty-headers`: a kernel, or a kernel's headers
- `linux-lqx`: a kernel, or a kernel's headers
- `linux-lqx-headers`: a kernel, or a kernel's headers
- `linux-lts61`: a kernel, or a kernel's headers
- `linux-lts61-headers`: a kernel, or a kernel's headers
- `linux-lts612`: a kernel, or a kernel's headers
- `linux-lts612-headers`: a kernel, or a kernel's headers
- `linux-lts66`: a kernel, or a kernel's headers
- `linux-lts66-headers`: a kernel, or a kernel's headers
- `linux-mainline`: a kernel, or a kernel's headers
- `linux-mainline-headers`: a kernel, or a kernel's headers
- `linux-nitrous`: a kernel, or a kernel's headers
- `linux-nitrous-headers`: a kernel, or a kernel's headers
- `linux-tachyon`: a kernel, or a kernel's headers
- `linux-tachyon-headers`: a kernel, or a kernel's headers
- `linux-vfio`: a kernel, or a kernel's headers
- `linux-vfio-headers`: a kernel, or a kernel's headers
- `linux-vfio-lts`: a kernel, or a kernel's headers
- `linux-vfio-lts-headers`: a kernel, or a kernel's headers
- `linux-x64v2`: a kernel, or a kernel's headers
- `linux-x64v2-headers`: a kernel, or a kernel's headers
- `linux-x64v3`: a kernel, or a kernel's headers
- `linux-x64v3-headers`: a kernel, or a kernel's headers
- `linux-x64v4`: a kernel, or a kernel's headers
- `linux-x64v4-headers`: a kernel, or a kernel's headers
- `linux-xanmod-edge-x64v3`: a kernel, or a kernel's headers
- `linux-xanmod-edge-x64v3-headers`: a kernel, or a kernel's headers
- `linux-xanmod-lts`: a kernel, or a kernel's headers
- `linux-xanmod-lts-headers`: a kernel, or a kernel's headers
- `linux-xanmod-rt`: a kernel, or a kernel's headers
- `linux-xanmod-rt-headers`: a kernel, or a kernel's headers
- `linux-xanmod-x64v2`: a kernel, or a kernel's headers
- `linux-xanmod-x64v2-headers`: a kernel, or a kernel's headers
- `linux-xanmod-x64v3`: a kernel, or a kernel's headers
- `linux-xanmod-x64v3-headers`: a kernel, or a kernel's headers
- `linux-znver2`: a kernel, or a kernel's headers
- `linux-znver2-headers`: a kernel, or a kernel's headers
- `linux-znver3`: a kernel, or a kernel's headers
- `linux-znver3-headers`: a kernel, or a kernel's headers
- `linux-znver4`: a kernel, or a kernel's headers
- `linux-znver4-headers`: a kernel, or a kernel's headers
- `linux-znver5`: a kernel, or a kernel's headers
- `linux-znver5-headers`: a kernel, or a kernel's headers
- `python-scikit-commpy`: needs `python-nose`, which nothing here provides
- `quartus-130`: needs `lib32-libpng12`, which nothing here provides
- `sonarr`: needs `aspnet-runtime-6.0`, which nothing here provides
- `systemd-boot-pacman-hook`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-cron`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-cron-next-git`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-guest-user`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `systemd-oomd-defaults`: systemd or a part of it (Escapement's init is lark-init; systemd-compat stands in)
- `webcord-git`: needs `electron44.4.3`, which nothing here provides
- `wings3d`: needs `erlang-cl`, which nothing here provides
- `wl-gammactl`: needs `wlroots0.19`, which nothing here provides

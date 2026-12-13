# Motorola Moto G (2014) (`motorola-titan`)

> **Port in progress.** The mainline kernel boots postmarketOS (console,
> USB SSH) on titan. The Cheip OS shell is the next step: it needs a
> DRM/KMS panel driver, and the titan device tree only has a
> simple-framebuffer for now.

Moto G 2014 (XT1063/XT1064/XT1068/XT1069, codename titan_umtsds):
MSM8626 (Snapdragon 400, 4x Cortex-A7 1.2 GHz), 1 GB RAM, Adreno 305,
720x1280 IPS, 8/16 GB eMMC + microSD.

Kernel: `linux-postmarketos-qcom-msm8226` rebuilt here at
v6.16.12-msm8226-u2 from msm8226-mainline — pmaports still carries
6.9.1 in that package, years before the titan device tree landed
(msm8226-mainline/linux PR #18, daviewales). The tree has the DTS but
no MDP panel node, no touch node and no audio yet.

Hardware notes from the tested unit (XT1068, rev 0x8400, ex-LineageOS
15.1, dump kept by the maintainer outside this repo):

- Stock DTB panels: JDI 720p video v0/v1, INX 720p v0, SSD2080M,
  NT35590, HX8394A — the actual panel on a unit varies.
- Touch: Synaptics DSX (s2716) on I2C at 0x20, firmware
  `BLU_synaptics-s2716-*-titan.tdat` in stock firmware.
- Wi-Fi: WCN36xx (prima), firmware in the stock `wlan/prima` blobs.
- Partitions: boot = mmcblk0p31, userdata = mmcblk0p38,
  modemst1/2 + fsg hold the IMEI — back them up before installing.
- Audio routing: stock `mixer_paths.xml` is in the maintainer dump;
  it becomes the UCM file once the WCD9306 codec path works mainline.

## Install

Cheip OS runs from the internal memory (userdata), started by lk2nd
in the boot partition. Android is gone after this; back up the phone
first. Steps in [`install.json`](install.json). The short form:

1. Unlocked bootloader (Motorola unlock code), phone in fastboot.
2. `fastboot flash boot lk2nd-msm8226.img` (built by [`build.sh`](build.sh)).
3. `fastboot flash userdata motorola-titan.img`.
4. `fastboot reboot`.

## Build the image (Linux PC)

pmbootstrap needs root-level chroot and many GB of disk; build on a
PC, not on the phone.

```sh
pmbootstrap init                       # any device for now
sh devices/motorola-titan/build/prepare-aports.sh "$(pmbootstrap config aports)" "$PWD"
pmbootstrap config device qcom-msm8226
sh scripts/pmaports-cheip.sh           # puts Cheip OS in pmaports, UI=cheip
pmbootstrap install --zap -p 147147    # first password, change it at first start
pmbootstrap export out                 # out/boot.img + out/qcom-msm8226.img
sh devices/motorola-titan/build.sh     # lk2nd-msm8226.img for the boot partition
```

Note: `pmbootstrap export` names the rootfs image after the pmOS
device (`qcom-msm8226.img`); release images are renamed to
`motorola-titan.img`.

## What's here

- [`device.json`](device.json): status, what works (per PR #18, tested
  under postmarketOS: simplefb display, USB, eMMC storage, power and
  volume keys, vibrator).
- [`build.sh`](build.sh): custom `lk2nd-msm8226` for titan (its own
  compatible and DTB hint — the board id collides upstream).
- [`build/prepare-aports.sh`](build/prepare-aports.sh): installs the
  device and kernel packages below into a pmaports clone.
- [`device-qcom-msm8226/`](device-qcom-msm8226): the generic MSM8226
  pmOS device package (no longer in pmaports).
- [`kernel/`](kernel): APKBUILD for linux-postmarketos-qcom-msm8226
  v6.16.12-msm8226-u2 + the config Cheip OS already uses for the
  Lumia msm8226 kernel. New fixes go in as numbered patches here.

## Next hardware steps (in PORTING.md order)

1. Panel: add the MDP node + a mainline panel driver for the JDI/INX
   720p panels (downstream DTB has the timings).
2. Touch: Synaptics s2716 node (I2C 0x20) once the driver path is known.
3. Wi-Fi: wcn36xx/prima firmware loading from the stock blobs.
4. Audio: WCD9306 via the Cheip audio config, UCM from mixer_paths.
5. Modem, camera, suspend: last, as on the other ports.

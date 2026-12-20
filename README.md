# LTE indicator for ExtremeROM

A small KernelSU module that shows **LTE** instead of **4G**, and **LTE+** instead of **4G+**, in the status bar of Samsung One UI 7.

**Before**

![Status bar showing 4G+ before installing the module](images/before.jpg)

**After**

![Status bar showing LTE+ after installing the module](images/after.jpg)

| Before | After |
|---|---|
| 4G | LTE |
| 4G+ | LTE+ |
| G, E, 3G, H, H+, 5G | unchanged |

It only changes the label. Your phone connects to the same networks at the same speed, and the modem, APN and network mode settings are not touched.

**[Download the latest release](https://github.com/dyaax/lte-indicator/releases/latest)**

## Compatibility

| Setup | Status |
|---|---|
| Galaxy S10+ (SM-G975F), ExtremeROM Nexus 2.6.1, Android 15, KernelSU-Next | Tested, works |
| Other phones on ExtremeROM with One UI 7 | Should work, not tested |
| Other One UI 7 ROMs | May work, not tested |
| Magisk | Standard module layout, not tested |
| Android versions other than 15 | Refused by the installer |

The installer checks that your SystemUI has the needed switch and that your carrier file can be patched. If not, it stops without changing anything.

## Install

1. Download `lte-indicator-v1.0.0.zip` from the release page. Do not unzip it.
2. Open KernelSU-Next, go to **Modules**, tap **Install** and choose the ZIP.
3. Check that the log ends with "Checks passed".
4. Reboot.

Root modules can cause boot problems. Read [Recovery](#recovery) first and use this at your own risk.

## Turn it on or off

Tap the module's **Action** button. It switches the labels and restarts SystemUI, so the screen may flicker. If the label does not change, reboot. This button has not been tested yet.

## Uninstall

Remove the module in KernelSU-Next and reboot. Nothing on the system partitions is changed, so there is nothing to restore.

## Recovery

If the phone does not boot properly, use any one of these:

- **KernelSU safe mode:** during boot, after the first logo, press Volume Down repeatedly (more than three times). Modules are disabled.
- **Root shell over ADB:** `touch /data/adb/modules/lte_indicator/disable`, then reboot.
- **Custom recovery** that can read `/data`: create that same `disable` file, or delete `/data/adb/modules/lte_indicator`.

## How it works

Many 4G to LTE mods replace icons or the whole SystemUI app. This one does not need to, because One UI 7 already contains a switch for it. Samsung uses it for carriers that prefer the LTE name.

SystemUI turns on `USE_LTE_INSTEAD_OF_4G` when the carrier setting `CscFeature_SystemUI_ConfigOverrideDataIcon` equals `LTE`. It then picks Samsung's own icons:

| Network | Switch off | Switch on |
|---|---|---|
| LTE | `FOUR_G` | `LTE` |
| LTE with carrier aggregation | `FOUR_G_PLUS` | `LTE_PLUS` |

On each boot, before SystemUI starts, the module:

1. finds the active carrier file (`cscfeature.xml`), so no carrier is hardcoded;
2. decodes it and adds that one setting to a copy;
3. checks the copy, then mounts it over the original until the next reboot.

If any step fails, the original file stays in use. Patching takes about 0.15 seconds on an S10+.

## Limits

- Some carriers have their own Samsung icon branding, which can still replace the icon.
- Text elsewhere, such as "4G" in the Settings network mode list, is not changed.
- Reinstall the module after a ROM update so its checks run again.
- Root-hiding features that unmount modules for apps, or another module that replaces the same carrier file, may conflict with it.

See [TEST_REPORT.md](TEST_REPORT.md) for what was and was not tested.

## Source

- `module/lte.sh`: finds, decodes, patches and mounts the carrier file.
- `module/post-fs-data.sh`: runs at boot.
- `module/action.sh`: the on/off button.
- `module/customize.sh`: install checks.
- `tools/build.py`: builds the ZIP with `python tools/build.py`.

## Credits

- [ExtremeROM](https://github.com/ExtremeXT/ExtremeROM)
- [OMCDecoder](https://github.com/soulr344/OMCDecoder), used as the reference for Samsung's carrier file encoding

This is an unofficial project, not affiliated with Samsung or ExtremeROM.

## Licence

[MIT](LICENSE)

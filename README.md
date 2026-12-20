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

The switch is a carrier setting. The module adds this one line to your carrier's settings:

```xml
<CscFeature_SystemUI_ConfigOverrideDataIcon>LTE</CscFeature_SystemUI_ConfigOverrideDataIcon>
```

When SystemUI sees that line, it turns on `USE_LTE_INSTEAD_OF_4G` and picks Samsung's own LTE icons:

| Network | Switch off | Switch on |
|---|---|---|
| LTE | `FOUR_G` (4G) | `LTE` (LTE) |
| LTE with carrier aggregation | `FOUR_G_PLUS` (4G+) | `LTE_PLUS` (LTE+) |

### What happens at each boot

1. Before SystemUI starts, the module finds your active carrier file, `cscfeature.xml`. No carrier is hardcoded.
2. It reads the file and decodes it, because Samsung stores it in an encoded form.
3. It saves a decoded copy in the module's own folder and adds the line above.
4. It checks that the copy is complete.
5. It mounts the copy over the original. Android now sees the copy, while the original stays unchanged underneath.

If any step fails, the original file stays in use and you see 4G as usual. Patching takes about 0.15 seconds on an S10+.

## Which files it touches

**Covered by a temporary mount (one file, never edited)**

| File | Why |
|---|---|
| `/optics/configs/carriers/.../<carrier>/conf/system/cscfeature.xml` | Your carrier's feature settings. The exact folder depends on your carrier code, for example `single/EUX`. |

**Created in the module's own folder, `/data/adb/modules/lte_indicator/`**

| File | Why |
|---|---|
| `cscfeature.xml` | The patched copy, made again at each boot |
| `status.txt` | One line saying whether the last boot worked |
| `off` | Exists only when you turned the labels off with the Action button |

The module's scripts are in that folder too.

**Only read**

| File or value | Why |
|---|---|
| `SystemUI.apk` | Checked once, during installation, to see if it has the switch |
| `mdc.system.path`, `persist.sys.omc_path` | System properties that say where the carrier file is |

**Not touched**

- `SystemUI.apk`, `framework-res.apk` and every other app or framework file
- Modem, radio, APN and network mode settings
- `customer_carrier_feature.json`, the carrier file next to the patched one
- The `/system`, `/vendor`, `/product` and `/optics` partitions, which are never written to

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

# Compatibility and test report

20 December 2026. Device: SM-G975F, ExtremeROM Nexus 2.6.1-e6b8553, Android 15, One UI 7.0, carrier config EUX, two SIMs, KernelSU-Next.

## Tested on this phone, without root

| Check | Result |
|---|---|
| Both SIMs start with `USE_LTE_INSTEAD_OF_4G=false`, `USE_LTE_CA_ICON=true` | Confirmed in the live SystemUI dump |
| Patch all carrier files in the ROM | 107 of 107 |
| Each output equals the original plus one setting (checked with a separate decoder) | 107 of 107 |
| The phone's own `SemCscFeature` class reads the patched EUX file as `LTE`, other settings identical | 21 of 21 country variants |
| Truncated, empty and garbage files are rejected with no output | 4 of 4 |
| Time added at boot by patching | About 0.15 s |
| The installer's SystemUI check finds the switch | Yes |

## Confirmed by reading this ROM's code

- The switch maps 4G to LTE and 4G+ to LTE+. Branches for G, E, 3G, H, H+ and 5G do not use it.
- Among SystemUI, framework, telephony-common, services, Settings, TeleService and TelephonyUI, only SystemUI contains the setting's name.
- 15 of the ROM's carrier files already contain this setting.

## Tested after installing in KernelSU-Next and rebooting

| Check | Result |
|---|---|
| The boot-time mount is active with the original file's SELinux label | Yes |
| `USE_LTE_INSTEAD_OF_4G` in the live SystemUI | `true` on both SIMs |
| Data SIM on LTE with carrier aggregation | Screenshot shows LTE+ |
| Data SIM on plain LTE | Screenshot shows LTE |
| SystemUI stability | Same process since boot and no SystemUI entries in the crash log, checked about 4 minutes after boot |
| Both SIMs registered on LTE | Yes |

## Not tested yet

- The Action button (on/off) and uninstalling.
- Other indicators (3G, H, E) on a live network. The code shows they do not use the switch.
- Further reboots and longer use.
- Magisk. The ZIP has the standard layout but was only tested on KernelSU-Next.

## Possible conflicts

- LSPosed and Iconify are installed. No enabled Iconify overlay appeared to target the mobile network icons, but LSPosed hooks were not inspected.
- Another module that replaces the same `cscfeature.xml` would conflict.
- A root-hiding feature that unmounts module files for apps could hide the change from SystemUI.

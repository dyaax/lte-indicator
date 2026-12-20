# Runs at install time. Stops if this ROM lacks the Samsung switch or cannot be patched.
. "$MODPATH/lte.sh"

[ "$API" = 35 ] || abort "! Needs Android 15 (One UI 7). This is API $API."
apk=/system/system_ext/priv-app/SystemUI/SystemUI.apk
[ -f "$apk" ] || apk=/system_ext/priv-app/SystemUI/SystemUI.apk
found=
for dex in classes3.dex classes.dex classes2.dex classes4.dex classes5.dex; do
    if unzip -p "$apk" "$dex" 2>/dev/null | grep -q "$KEY"; then found=1; break; fi
done
[ "$found" ] || abort "! This SystemUI does not have Samsung's LTE label switch."

target=$(find_target) || abort "! Carrier feature file not found."
ui_print "- Carrier file: $target"
generate "$target" "$MODPATH/cscfeature.xml" || abort "! Could not patch the carrier file."
rm -f "$MODPATH/cscfeature.xml"

# Keep the on/off choice when updating.
[ -f "/data/adb/modules/lte_indicator/off" ] && touch "$MODPATH/off"
ui_print "- Checks passed. Reboot to see LTE / LTE+."

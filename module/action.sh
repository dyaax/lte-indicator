#!/system/bin/sh
# Action button: switches LTE labels on or off, then restarts SystemUI.
MODDIR=${0%/*}
# Work in the global mount namespace so that SystemUI sees the change.
if [ "$1" != global ]; then
    exec /system/bin/nsenter -t 1 -m -- /system/bin/sh "$MODDIR/action.sh" global
fi
. "$MODDIR/lte.sh"
if [ -f "$MODDIR/off" ]; then
    turn_on || exit 1
    rm -f "$MODDIR/off"
    echo "LTE / LTE+ labels are ON"
else
    turn_off || { echo "Could not unmount, nothing changed"; exit 1; }
    touch "$MODDIR/off"
    echo "LTE / LTE+ labels are OFF (ROM default)"
fi
echo "Restarting SystemUI, the screen may flicker"
echo "If the label does not change, reboot the phone"
/system/bin/pkill -f '^com.android.systemui$'
exit 0

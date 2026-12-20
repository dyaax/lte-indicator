#!/system/bin/sh
# Runs before SystemUI starts. Any failure leaves the stock file in place.
MODDIR=${0%/*}
. "$MODDIR/lte.sh"
if [ -f "$MODDIR/off" ]; then
    echo "Off: turned off with the Action button" > "$MODDIR/status.txt"
else
    turn_on > "$MODDIR/status.txt" 2>&1
fi
exit 0

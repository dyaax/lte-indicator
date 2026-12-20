# Shared functions. Sourced by post-fs-data.sh, action.sh and customize.sh.
KEY=CscFeature_SystemUI_ConfigOverrideDataIcon
BIN=/system/bin
SHIFTS="1 1 0 2 2 4 5 0 4 7 1 6 5 3 3 1 2 5 0 6 2 2 4 2 2 3 0 2 1 2 4 3 4 0 0 0 3 5 3 1 6 5 6 1 1 1 0 0 3 2 7 7 5 6 7 3 5 1 0 7 6 3 6 5 4 5 3 5 1 3 3 1 5 4 1 0 0 2 6 6 6 6 4 0 1 1 0 5 5 4 2 4 6 1 7 1 2 1 1 6 5 4 7 6 5 1 6 7 0 2 6 3 1 7 1 1 7 4 0 4 2 5 3 1 1 5 6 0 3 5 3 6 5 7 2 5 6 6 2 2 3 6 0 4 3 2 0 2 2 3 5 3 3 2 5 5 5 1 3 1 1 1 4 5 1 6 2 4 7 1 4 6 0 6 4 3 2 6 1 6 3 2 1 6 7 3 2 1 1 5 6 7 2 2 2 7 4 6 7 5 3 1 4 2 7 1 6 2 4 1 5 6 5 4 5 0 1 1 6 3 7 2 0 2 5 0 1 3 3 2 6 7 7 2 5 6 0 4 1 2 5 3 7 6 5 2 5 2 0 1 3 1 4 3 4 2"
SALTS="65 197 33 222 107 28 149 55 78 17 175 6 176 135 221 233 72 122 193 213 68 119 178 145 196 31 60 57 92 168 156 187 150 91 69 93 110 23 93 53 212 205 64 176 46 2 252 12 211 80 212 221 145 228 190 140 39 2 229 211 204 125 39 66 166 63 151 189 84 199 252 252 101 166 81 10 223 1 67 199 185 18 182 102 96 167 64 239 54 162 172 190 14 119 121 2 178 177 89 63 93 109 178 205 66 220 32 86 3 198 241 92 58 2 167 176 243 255 122 252 48 63 212 59 100 214 211 59 249 239 202 34 202 71 192 230 169 176 239 212 218 144 70 10 150 95 232 252 138 45 171 243 85 25 154 137 13 219 116 46 187 59 42 166 218 151 101 137 220 97 253 194 165 159 131 17 14 106 184 137 99 111 20 18 229 113 64 232 74 196 156 26 56 212 186 12 205 156 224 245 26 48 139 98 163 51 231 177 225 97 87 151 192 7 243 155 33 134 5 152 89 212 139 63 176 250 185 146 227 151 116 107 163 91 215 243 20 141 178 43 79 134 6 102 224 52 138 205 72 152 41 218 124 72 130 221"

# Path of the carrier feature file that SemCscFeature reads on this boot.
find_target() {
    for d in "$(getprop mdc.system.path)" "$(getprop persist.sys.omc_path)/system"; do
        [ -s "$d/cscfeature.xml" ] && { echo "$d/cscfeature.xml"; return 0; }
    done
    return 1
}

# Samsung's encoding: rotate each byte left, XOR with a salt, then gunzip.
# Same algorithm as SemCscFeature.decode() in framework.jar.
decode() {
    $BIN/xxd -p "$1" | $BIN/awk -v shifts="$SHIFTS" -v salts="$SALTS" '
        BEGIN { split(shifts, S, " "); split(salts, X, " "); hex = "0123456789abcdef" }
        {
            for (c = 1; c < length($0); c += 2) {
                b = (index(hex, substr($0, c, 1)) - 1) * 16 + index(hex, substr($0, c + 1, 1)) - 1
                k = n++ % 256 + 1
                p = 2 ^ S[k]
                b = (b * p) % 256 + int(b * p / 256)
                x = X[k]; r = 0
                for (bit = 1; bit < 256; bit *= 2) {
                    if (b % 2 != x % 2) r += bit
                    b = int(b / 2); x = int(x / 2)
                }
                printf "%02x", r
            }
            print ""
        }' | $BIN/xxd -r -p | $BIN/gzip -dc
}

# generate <original> <output>: the same file plus the LTE setting.
# Fails, leaving no output, unless the result looks complete.
generate() {
    rm -f "$2" "$2.tmp"
    if $BIN/head -n 1 "$1" | $BIN/grep -q '<?xml'; then
        $BIN/cat "$1" > "$2.tmp"
    else
        decode "$1" > "$2.tmp"
    fi
    $BIN/sed -e "/<$KEY>/d" "$2.tmp" | $BIN/awk -v line="    <$KEY>LTE</$KEY>" '
        { print }
        !done && /<FeatureSet>/ { print line; done = 1 }' > "$2"
    rm -f "$2.tmp"
    if $BIN/head -n 1 "$2" | $BIN/grep -q '<?xml' &&
       [ "$($BIN/grep -c "<$KEY>LTE</$KEY>" "$2")" = 1 ] &&
       $BIN/tail -n 1 "$2" | $BIN/grep -q '</SamsungMobileFeature>'; then
        return 0
    fi
    rm -f "$2"
    return 1
}

is_mounted() { $BIN/grep -q " $1 " /proc/mounts; }

turn_on() {
    target=$(find_target) || { echo "Carrier feature file not found, nothing changed"; return 1; }
    is_mounted "$target" && { echo "Already on: $target"; return 0; }
    generate "$target" "$MODDIR/cscfeature.xml" || { echo "Could not patch $target, nothing changed"; return 1; }
    chmod 644 "$MODDIR/cscfeature.xml"
    context=$($BIN/ls -Z "$target"); context=${context%% *}
    $BIN/chcon "$context" "$MODDIR/cscfeature.xml" &&
        $BIN/mount -o bind "$MODDIR/cscfeature.xml" "$target" &&
        echo "On: $target" && return 0
    echo "Could not mount over $target, nothing changed"
    return 1
}

turn_off() {
    target=$(find_target) || return 0
    is_mounted "$target" || return 0
    $BIN/umount "$target"
}

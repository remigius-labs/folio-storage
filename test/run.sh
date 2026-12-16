#!/bin/sh
# Runs the poll command against a fake df.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir "$work/bin"
pass=0; failed=0
check() { if printf '%s' "$out" | jq -e "$2" >/dev/null 2>&1; then pass=$((pass+1)); echo "ok   $1"; else failed=$((failed+1)); echo "FAIL $1"; echo "     $out"; fi; }
# Like the real df, the fake one refuses -P together with --output.
fake() { { echo '#!/bin/sh'; echo 'case " $* " in *" -P "*) echo "df: options -P and --output are mutually exclusive" >&2; exit 1 ;; esac'; echo "cat <<'DF'"; cat; echo 'DF'; } > "$work/bin/df"; chmod +x "$work/bin/df"; }
run() { out=$(PATH="$work/bin:$PATH" "$here/plugin/storage/disks"); }

# The bar's glyphs: full left, middle, right, then empty left, middle, right.
FL=''; FM=''; FR=''; EL=''; EM=''; ER=''

fake <<'IN'
Filesystem       Type          1B-blocks         Used     Available Mounted on
/dev/mapper/root btrfs     1000000000000 200000000000 800000000000 /var/log
/dev/mapper/root btrfs     1000000000000 200000000000 800000000000 /
/dev/mapper/root btrfs     1000000000000 200000000000 800000000000 /home
/dev/nvme0n1p1   vfat         2145386496    407896064    1737490432 /boot
tmpfs            tmpfs       16000000000         1000   15999999000 /tmp
/dev/sda1        exfat      128000000000 120000000000    8000000000 /run/media/you/My Stick
/dev/sdb1        ext4         1000000000            0    1000000000 /run/media/you/empty
/dev/sdc1        ext4         1000000000   1000000000             0 /run/media/you/full
/dev/sdd1        ext4       100000000000    400000000   99600000000 /run/media/you/crumb
/dev/sde1        ext4         1000000000            0             0 /run/media/you/odd
IN
run
check "one row per disk; boot, tmpfs and a disk reporting no space left out" '.items | length == 5'
check "a disk mounted three times shows once, at /" '.items[0].id == "/"'
check "20 percent used is two of nine steps" ".items[0].name == \"$FL$FM$EM$EM$EM$EM$EM$EM$ER\""
check "free space as the subtitle" '.items[0].subtitle == "20% used, 745 GB free"'
check "a path with a space survives, its name is in the details" ".items[1].id == \"/run/media/you/My Stick\" and .items[1].name == \"$FL$FM$FM$FM$FM$FM$FM$FM$ER\" and .items[1].details[0] == [\"Disk\", \"My Stick\"]"
check "an empty disk has no full step" ".items[2].name == \"$EL$EM$EM$EM$EM$EM$EM$EM$ER\""
check "a full disk has every step full" ".items[3].name == \"$FL$FM$FM$FM$FM$FM$FM$FM$FR\""
check "a nearly empty disk still shows one step" ".items[4].name == \"$FL$EM$EM$EM$EM$EM$EM$EM$ER\""
check "the icon is a ring that fills with the disk" '[.items[].icon] == ["icons/ring-02.svg", "icons/ring-11.svg", "icons/ring-00.svg", "icons/ring-12.svg", "icons/ring-01.svg"]'
check "opening a row does nothing" '[.items[].open] | unique == [{"run": ["true"]}]'
check "every row is nine steps" '[.items[].name | length] | unique == [9]'
check "details carry the disk, percentage, used, free, size and the path" '.items[0].details | length == 6 and .[0] == ["Disk", "System"] and .[1] == ["Full", "20%"] and .[5][1] == "/"'

fake <<'IN'
Filesystem Type 1B-blocks Used Available Mounted on
IN
run
check "no disks gives an empty list" '.items == []'

printf '#!/bin/sh\nexit 1\n' > "$work/bin/df"; run
check "df failing gives an empty list" '.items == []'

n=$(ls "$here/plugin/storage/icons" | wc -l)
if [ "$n" -eq 13 ]; then pass=$((pass+1)); echo "ok   all thirteen ring icons are there"; else failed=$((failed+1)); echo "FAIL thirteen ring icons, found $n"; fi

printf '\n%s passed, %s failed\n' "$pass" "$failed"; [ "$failed" -eq 0 ]

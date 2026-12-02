#!/system/bin/sh

LOG_FILE="/tmp/module.log"
SEARCH_DIRS="/lib/modules /vendor/lib/modules"

{
    echo "============================================================"
    echo "TWRP module probe started: $(date)"
    echo "Kernel release: $(uname -r)"
    echo "============================================================"
} >> "$LOG_FILE"

ok_count=0
fail_count=0

for base_dir in $SEARCH_DIRS; do
    if [ ! -d "$base_dir" ]; then
        echo "[SKIP] Directory not present: $base_dir" >> "$LOG_FILE"
        continue
    fi

    echo "[INFO] Scanning $base_dir" >> "$LOG_FILE"
    find "$base_dir" -type f -name "*.ko" 2>/dev/null | sort | while IFS= read -r mod_path; do
        err_out=$(insmod "$mod_path" 2>&1)
        rc=$?
        if [ "$rc" -eq 0 ]; then
            echo "[OK]   $mod_path" >> "$LOG_FILE"
            ok_count=$((ok_count + 1))
        else
            clean_err=$(printf '%s' "$err_out" | tr '\n' ' ')
            echo "[FAIL] $mod_path | rc=$rc | ${clean_err}" >> "$LOG_FILE"
            fail_count=$((fail_count + 1))
        fi
    done
done

{
    echo "------------------------------------------------------------"
    echo "Finished: $(date)"
    echo "Loaded modules in /proc/modules:"
    cat /proc/modules 2>/dev/null
    echo "============================================================"
} >> "$LOG_FILE"

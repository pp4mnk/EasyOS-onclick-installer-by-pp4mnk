#!/bin/bash
# EasyOS OneClick Installer
# Install EasyOS alongside Windows without deleting Windows
# by pp4mnk
#
# Prototype / Safe mode by default
# Requires: yad, lsblk, blkid, parted, ntfsresize, grub-install, update-grub

APP="EasyOS OneClick Installer - by pp4mnk"
REAL_MODE=0

[ "$1" = "--real" ] && REAL_MODE=1

need_root() {
    if [ "$(id -u)" != "0" ]; then
        yad --error --title="$APP" \
            --text="This installer must be run as root."
        exit 1
    fi
}

check_tools() {
    MISSING=""
    for cmd in yad lsblk blkid parted; do
        command -v "$cmd" >/dev/null 2>&1 || MISSING="$MISSING $cmd"
    done

    if [ -n "$MISSING" ]; then
        yad --error --title="$APP" \
            --text="Missing required tools:$MISSING"
        exit 1
    fi
}

welcome() {
    yad --center --width=520 --height=260 \
        --title="$APP" \
        --image="drive-harddisk" \
        --text="<b>Welcome to EasyOS OneClick</b>\n\nInstall EasyOS without deleting Windows.\n\n<b>by pp4mnk</b>\n\nThis prototype runs in safe mode unless launched with:\n\n<tt>easyos-oneclick-installer --real</tt>" \
        --button="Cancel":1 \
        --button="Install EasyOS":0

    [ $? -ne 0 ] && exit 0
}

detect_windows() {
    WINDOWS_PART=$(blkid | grep -i "TYPE=\"ntfs\"" | head -n1 | cut -d: -f1)

    if [ -n "$WINDOWS_PART" ]; then
        yad --info --center --width=500 \
            --title="$APP" \
            --text="<b>Windows detected</b>\n\nPartition found:\n<tt>$WINDOWS_PART</tt>\n\nRecommended mode:\n\n✓ Keep Windows\n✓ Install EasyOS alongside Windows\n✓ Add EasyOS to the boot menu"
    else
        yad --warning --center --width=500 \
            --title="$APP" \
            --text="Windows was not detected automatically.\n\nYou can continue, but this prototype is mainly designed for installing EasyOS alongside Windows."
    fi
}

select_disk() {
    DISK=$(lsblk -dpno NAME,SIZE,MODEL | grep -v "loop" | yad \
        --list --center --width=650 --height=300 \
        --title="$APP" \
        --text="Choose the disk where EasyOS will be installed:" \
        --column="Disk information" \
        --button="Cancel":1 \
        --button="Continue":0)

    [ $? -ne 0 ] && exit 0

    TARGET_DISK=$(echo "$DISK" | awk '{print $1}')

    if [ -z "$TARGET_DISK" ]; then
        yad --error --title="$APP" --text="No disk selected."
        exit 1
    fi
}

choose_size() {
    SIZE=$(yad --scale --center --width=520 \
        --title="$APP" \
        --text="Choose space for EasyOS\n\nRecommended: 40 GB\n\nWindows will be preserved." \
        --min-value=20 \
        --max-value=200 \
        --value=40 \
        --step=10 \
        --print-partial=0)

    [ -z "$SIZE" ] && exit 0
}

summary() {
    MODE_TEXT="SAFE SIMULATION MODE"

    [ "$REAL_MODE" = "1" ] && MODE_TEXT="REAL INSTALLATION MODE"

    yad --center --width=560 --height=320 \
        --title="$APP" \
        --image="dialog-warning" \
        --text="<b>Ready to install EasyOS</b>\n\nMode: <b>$MODE_TEXT</b>\n\nDisk:\n<tt>$TARGET_DISK</tt>\n\nSpace for EasyOS:\n<b>${SIZE} GB</b>\n\nPlanned actions:\n\n✓ Keep Windows\n✓ Resize Windows partition if needed\n✓ Create EasyOS partition\n✓ Copy EasyOS files\n✓ Install boot menu\n✓ Add Windows and EasyOS entries\n\n<b>by pp4mnk</b>" \
        --button="Cancel":1 \
        --button="Install":0

    [ $? -ne 0 ] && exit 0
}

run_step() {
    echo "# $1"
    sleep 1
}

simulate_install() {
    (
        echo "10"
        run_step "Detecting Windows..."

        echo "25"
        run_step "Checking disk layout..."

        echo "40"
        run_step "Preparing ${SIZE} GB for EasyOS..."

        echo "55"
        run_step "Creating EasyOS partition..."

        echo "70"
        run_step "Copying EasyOS system files..."

        echo "85"
        run_step "Configuring boot menu..."

        echo "100"
        run_step "Finished."
    ) | yad --progress --center --width=520 \
        --title="$APP" \
        --text="Installing EasyOS..." \
        --percentage=0 \
        --auto-close
}

real_install() {
    yad --question --center --width=560 \
        --title="$APP" \
        --text="<b>REAL MODE WARNING</b>\n\nThis can modify disk partitions.\n\nOnly continue if you have backups and know what you are doing.\n\nContinue?"

    [ $? -ne 0 ] && exit 0

    (
        echo "10"
        echo "# Detecting Windows..."
        sleep 1

        echo "25"
        echo "# Checking disk..."
        parted "$TARGET_DISK" print
        sleep 1

        echo "40"
        echo "# Real partition resizing is not enabled yet."
        sleep 1

        echo "55"
        echo "# Placeholder: ntfsresize would run here."
        sleep 1

        echo "70"
        echo "# Placeholder: parted would create EasyOS partition here."
        sleep 1

        echo "85"
        echo "# Placeholder: EasyOS files would be copied here."
        sleep 1

        echo "95"
        echo "# Placeholder: GRUB would be installed here."
        sleep 1

        echo "100"
        echo "# Finished."
        sleep 1
    ) | yad --progress --center --width=560 \
        --title="$APP" \
        --text="Running real installer skeleton..." \
        --percentage=0 \
        --auto-close
}

finish() {
    yad --info --center --width=520 \
        --title="$APP" \
        --text="<b>EasyOS OneClick process completed.</b>\n\nIn this prototype, the safe installer flow is ready.\n\nNext step: connect the real EasyOS copy/install commands.\n\n<b>by pp4mnk</b>"
}

need_root
check_tools
welcome
detect_windows
select_disk
choose_size
summary

if [ "$REAL_MODE" = "1" ]; then
    real_install
else
    simulate_install
fi

finish
exit 0
# clover unlock

English | [中文](README_zh.md)

 - No disassembly, no 9008 EDL flash, no authorization needed. Unlock the Xiaomi Pad 4 / 4 PLUS bootloader with just one USB cable.

## Quick start

**Double-click `extract-and-run.bat`** — this is the only file you need to click after extracting the GitHub zip.
It sets the working directory correctly and shows a menu, no path issues.

Do NOT double-click any .bat from inside Windows Explorer's zip preview window.

## Usage

Boot the tablet into the system, enable USB debugging, plug it into the PC.
Select the script that matches your device from the menu:

| Device state | Run |
| --- | --- |
| Not rooted | `root-and-unlock.bat` (auto root + unlock) |
| Already rooted | `only-unlock.bat` (unlock only) |
| Unlock images already flashed (only the fastboot step left) | `fastboot-unlock.bat` (no root needed, no writes) |
| Last run failed halfway | Reboot the tablet and run `root-and-unlock.bat` again; if root is already in but unlock didn't finish, use `retry-root.bat` |

- First boot after unlocking wipes data and takes a while, just let it finish.

- No USB debugging but have root: copy the three files in `payload/cul/` and
  `payload/unlock_payload_local.sh` to `/sdcard/cul/` on the tablet via MTP,
  run `su -c sh /sdcard/cul/unlock_payload_local.sh` in a terminal app to write
  the partitions, then boot to fastboot and run `fastboot-unlock.bat` on the PC.

- Click "Allow" on the Windows firewall prompt on first run.

## Notes

- Unlocking **wipes all data**, back up your stuff first.
- Keep the battery charged and the USB cable stable the whole time.
- Partition backups are saved in the `backup_<timestamp>` folder in case something goes wrong.

## How it works

  - Gets root via CVE-2019-2215, then writes the patched bootloader images to the four xbl / abl partitions. Thanks to RxinnotRstar for the [CVE-2019-2215-ForMIpad4-NEW-GUI](https://github.com/RxinnotRstar/CVE-2019-2215-ForMIpad4-NEW-GUI) project!
  - Reboots into fastboot and runs `oem unlock` with the `unlock.bin` token.

## Files

```
extract-and-run.bat   GitHub zip entry point (menu, no path issues)
root-and-unlock.bat / only-unlock.bat / retry-root.bat / cleanup-device.bat
fastboot-unlock.bat   finishes the unlock in fastboot when images are already flashed (no root)
payload/              unlock images, token, on-device write script
adb_root/             root exploit + SuperSU
runtime/              adb / fastboot
```

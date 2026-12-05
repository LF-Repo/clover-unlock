# clover unlock

 - No disassembly, no 9008 EDL flash. Unlock the bootloader with just one USB cable.

## Usage

 - 1. Boot the tablet into the system, enable USB debugging, plug it into the PC
 - 2. Double-click the script that matches your device:

| Device state | Run |
| --- | --- |
| Not rooted | `root-and-unlock.bat` (auto root + unlock, one click) |
| Already rooted | `only-unlock.bat` (unlock only) |
| Last run failed halfway | Reboot the tablet and run `root-and-unlock.bat` again; if root is already in but unlock didn't finish, use `retry-root.bat` |

 - 3. First boot after unlocking wipes data and takes a while, just let it finish.

 - Click "Allow" on the Windows firewall prompt on first run.

## Notes

- Unlocking **wipes all data**, back up your stuff first.
- Keep the battery charged and the USB cable stable the whole time.
- Partition backups are saved in the `backup_<timestamp>` folder in case something goes wrong.

## How it works

 - Gets root via CVE-2019-2215, then writes the patched bootloader images to the four xbl / abl partitions
 - Reboots into fastboot and runs `oem unlock` with the `unlock.bin` token.

## Files

```
root-and-unlock.bat / only-unlock.bat / retry-root.bat / cleanup-device.bat
payload/          patched images, unlock token, on-device write script
adb_root/         root exploit (with source) + SuperSU
runtime/          adb / fastboot
```

# clover unlock

[English](README.md) | 中文

 - 不用拆机 9008 线刷、不用授权，一条数据线完成 小米平板 4 / 4 PLUS bootloader 解锁。

## 快速开始

**解压后只双击 `extract-and-run.bat`** —— 这是 GitHub zip 下载后你唯一需要点的文件。
它自动修正工作目录并弹出菜单，不会出现路径找不到闪退。

不要在 Windows 资源管理器的 zip 预览窗口里直接双击任何 .bat。

[English](README.md) | 中文

## 使用

平板开机进系统，打开 USB 调试，连上电脑
按设备状态双击对应脚本：

| 设备状态 | 运行 |
| --- | --- |
| 无 root | `root-and-unlock.bat`（自动提权 + 解锁） |
| 已提权 root | `only-unlock.bat`（只做解锁） |
| 已刷入解锁文件（只差 fastboot 解锁） | `fastboot-unlock.bat`（免 root，不写分区） |
| 上次跑到一半失败 | 重启平板后再跑一次 `root-and-unlock.bat`；root 已装上但解锁没完成用 `retry-root.bat` |

- 解锁后首次开机会清数据，时间较长，耐心等完。

- 没开 USB 调试但有 root：用 MTP 把 `payload/cul/` 里的三个文件和
  `payload/unlock_payload_local.sh` 复制到平板 `/sdcard/cul/`，终端 app 里
  `su -c sh /sdcard/cul/unlock_payload_local.sh` 写入分区，然后重启进
  fastboot 在电脑上跑 `fastboot-unlock.bat`。

- 首次运行 Windows 防火墙弹窗点"允许"。

## 注意

- 解锁会**清空全部数据**，先备份好自己的东西。
- 全程保持电量充足、USB 线稳定。
- 分区备份在 `backup_时间戳` 文件夹里，万一有问题可用

## 原理

 - 利用 CVE-2019-2215 取得 root，然后向 xbl / abl 四个分区写入解锁包。感谢RxinnotRstar 制作的 [CVE-2019-2215-ForMIpad4-NEW-GUI](https://github.com/RxinnotRstar/CVE-2019-2215-ForMIpad4-NEW-GUI)项目！
 - 重启进 fastboot 后用 `unlock.bin` 令牌执行 `oem unlock`。

## 文件

```
root-and-unlock.bat / only-unlock.bat / retry-root.bat / cleanup-device.bat
fastboot-unlock.bat   已刷入解锁文件时，fastboot 里补执行解锁（免 root）
payload/          解锁镜像、令牌、设备端写入脚本
adb_root/         提权程序+ SuperSU
runtime/          adb / fastboot
```

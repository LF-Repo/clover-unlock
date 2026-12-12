/* adb_root_cli.c — cve2215_clover 的独立命令行入口（无 JNI 依赖）。
 * 用法与 app 的 native 部分一致：
 *   adb_root auto <off_ep> <off_selinux> <off_modprobe> <脚本路径>
 *   adb_root leak
 * 日志默认 /data/local/tmp/cve2215_progress.log（源码内置路径）。
 * auto 模式成功后进程常驻（保活悬空 epoll），adb shell 会话结束不影响。 */
extern int cve2215_main(int argc, char **argv);
int main(int argc, char **argv) { return cve2215_main(argc, argv); }

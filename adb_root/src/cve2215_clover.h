#ifndef CVE2215_CLOVER_H
#define CVE2215_CLOVER_H

#include <setjmp.h>

#ifdef __cplusplus
extern "C" {
#endif

extern jmp_buf g_fail_jmp;
extern int g_jni_mode;

int cve2215_main(int argc, char **argv);
void cve2215_set_paths(const char *log_path, const char *trigger_path);
void cve2215_log_status(const char *msg);
void cve2215_set_keeper(const char *name);
int cve2215_run_jni(const char *log_path, const char *trigger_path,
                    const char *script,
                    unsigned long off_ep, unsigned long off_selinux,
                    unsigned long off_modprobe);

#ifdef __cplusplus
}
#endif

#endif

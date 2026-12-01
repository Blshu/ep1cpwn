//
//  RootHelper.m
//  epicpwn
//
//  Created by 블슈 on 12/1/26.
//

#import "RootHelper.h"
#import <spawn.h>
#import <sys/wait.h>
#import <xpc/xpc.h>
// iOS Private Persona API 선언
extern int posix_spawnattr_set_persona_np(const posix_spawnattr_t * __restrict, uid_t, uint32_t);
extern int posix_spawnattr_set_persona_uid_np(const posix_spawnattr_t * __restrict, uid_t);
extern int posix_spawnattr_set_persona_gid_np(const posix_spawnattr_t * __restrict, gid_t);

extern xpc_object_t xpc_pipe_create_from_port(mach_port_t port, int flags);
extern int xpc_pipe_routine(xpc_object_t pipe, xpc_object_t message, xpc_object_t *reply);
extern int64_t xpc_dictionary_get_int64(xpc_object_t xdict, const char *key);
extern mach_port_t bootstrap_port;

#define POSIX_SPAWN_PERSONA_FLAGS_OVERRIDE 1
#define LAUNCHD_DOMAIN_SYSTEM 1
#define LAUNCHD_ROUTINE_LOAD 800
#define LAUNCHD_ROUTINE_UNLOAD 801

int spawnRoot(NSString *path, NSArray<NSString *> *args) {
    NSMutableArray *allArgs = [NSMutableArray arrayWithObject:path];
    if (args) [allArgs addObjectsFromArray:args];
    
    const char **argv = malloc(sizeof(char *) * (allArgs.count + 1));
    for (NSUInteger i = 0; i < allArgs.count; i++) {
        argv[i] = [allArgs[i] UTF8String];
    }
    argv[allArgs.count] = NULL;
    
    posix_spawnattr_t attr;
    posix_spawnattr_init(&attr);
    // 핵심: 프로세스 실행 시 uid=0, gid=0 (root) 부여
    posix_spawnattr_set_persona_np(&attr, 99, POSIX_SPAWN_PERSONA_FLAGS_OVERRIDE);
    posix_spawnattr_set_persona_uid_np(&attr, 0);
    posix_spawnattr_set_persona_gid_np(&attr, 0);
    
    pid_t pid;
    extern char **environ;
    int status = posix_spawn(&pid, [path UTF8String], NULL, &attr, (char * const *)argv, environ);
    
    posix_spawnattr_destroy(&attr);
    free(argv);
    
    if (status == 0) {
        int exitStatus = 0;
        waitpid(pid, &exitStatus, 0);
        return WEXITSTATUS(exitStatus);
    }
    return status;
}

static int sendLaunchdRoutine(uint64_t routine, NSString *plistPath) {
    xpc_object_t dict = xpc_dictionary_create(NULL, NULL, 0);
    xpc_dictionary_set_uint64(dict, "subsystem", 3); // XPC_ROUTINE_SUBSYSTEM_LAUNCHD
    xpc_dictionary_set_uint64(dict, "handle", 0);
    xpc_dictionary_set_uint64(dict, "type", LAUNCHD_DOMAIN_SYSTEM);
    xpc_dictionary_set_uint64(dict, "routine", routine);
    
    // paths 배열에 .plist 경로 삽입
    xpc_object_t paths = xpc_array_create(NULL, 0);
    xpc_array_set_string(paths, XPC_ARRAY_APPEND, [plistPath UTF8String]);
    xpc_dictionary_set_value(dict, "paths", paths);
    
    xpc_dictionary_set_bool(dict, "enable", true);
    xpc_dictionary_set_bool(dict, "legacy", true);
    
    xpc_object_t pipe = xpc_pipe_create_from_port(bootstrap_port, 0);
    if (!pipe) return -1;
    
    xpc_object_t reply = NULL;
    int err = xpc_pipe_routine(pipe, dict, &reply);
    if (err == 0 && reply != NULL) {
        int64_t xpcErr = xpc_dictionary_get_int64(reply, "error");
        return (int)xpcErr;
    }
    return err;
}

int loadLaunchDaemonViaXPC(NSString *plistPath, BOOL unloadFirst) {
    if (unloadFirst) {
        sendLaunchdRoutine(LAUNCHD_ROUTINE_UNLOAD, plistPath);
    }
    return sendLaunchdRoutine(LAUNCHD_ROUTINE_LOAD, plistPath);
}

NSString *spawnWithInjection(NSString *binaryPath, NSString *dylibPath) {
    const char *argv[] = {[binaryPath UTF8String], NULL};
    NSString *dyldEnv = [NSString stringWithFormat:@"DYLD_INSERT_LIBRARIES=%@", dylibPath];
    const char *envp[] = {
        [dyldEnv UTF8String],
        "PATH=/usr/bin:/bin:/usr/sbin:/sbin",
        NULL
    };
    
    pid_t pid;
    int status = posix_spawn(&pid, [binaryPath UTF8String], NULL, NULL, (char * const *)argv, (char * const *)envp);
    if (status != 0) {
        return [NSString stringWithFormat:@"주입 실행 실패: %s (%d)", strerror(status), status];
    }
    return [NSString stringWithFormat:@"주입 프로세스 실행됨 (PID: %d)", pid];
}

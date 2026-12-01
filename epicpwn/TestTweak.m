//
//  TestTweak.m
//  epicpwn
//
//  Created by 블슈 on 12/1/26.
//

#import <Foundation/Foundation.h>

__attribute__((constructor))
static void onTweakLoad(void) {
    NSString *procName = [[NSProcessInfo processInfo] processName];
    NSString *log = [NSString stringWithFormat:@"ElleKit injected into %@ (PID: %d)!\n", procName, getpid()];
    [log writeToFile:@"/var/jb/tmp/tweak_loaded.txt" atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

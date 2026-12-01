//
//  RootHelper.h
//  epicpwn
//
//  Created by 블슈 on 12/1/26.
//

#import <Foundation/Foundation.h>

int spawnRoot(NSString *path, NSArray<NSString *> *args);
int loadLaunchDaemonViaXPC(NSString *plistPath, BOOL unloadFirst);
NSString *spawnWithInjection(NSString *binaryPath, NSString *dylibPath);

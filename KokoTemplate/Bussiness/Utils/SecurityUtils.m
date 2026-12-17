//
//  SecurityUtils.m
//  KokoTemplate
//
//  Created by UP180 Enrique Martinez Gutierrez on 22/04/26.
//  Copyright © 2026 Coppel. All rights reserved.
//

#import "SecurityUtils.h"
#import <UIKit/UIKit.h>
#import <LocalAuthentication/LocalAuthentication.h>

@implementation SecurityUtils

+ (BOOL)isJailbroken {
#if TARGET_IPHONE_SIMULATOR || SAUCELABS_TESTING
    return NO;
#endif
    
    NSArray *paths = @[
        @"/Applications/Cydia.app",
        @"/Library/MobileSubstrate/MobileSubstrate.dylib",
        @"/bin/bash",
        @"/usr/sbin/sshd",
        @"/etc/apt",
        @"/private/var/lib/apt/",
    ];
    
    for (NSString *path in paths) {
        if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
            return YES;
        }
    }
    
    if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"cydia://"]]) {
        return YES;
    }
    
    NSError *error = nil;
    NSString *test = @"test";
    [test writeToFile:@"/private/test.txt"
           atomically:YES
             encoding:NSUTF8StringEncoding
                error:&error];
    
    if (error == nil) {
        [[NSFileManager defaultManager] removeItemAtPath:@"/private/test.txt" error:nil];
        return YES;
    }
    
    return NO;
}

+ (BOOL)isDeviceSecure {
#if SAUCELABS_TESTING
    return YES;
#endif
    LAContext *context = [[LAContext alloc] init];
    NSError *error = nil;
    return [context canEvaluatePolicy:LAPolicyDeviceOwnerAuthentication error:&error];
}

@end

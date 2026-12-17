//
//  UIApplication+AppVersion.m
//  Copyright © 2017 kokonutstudio. All rights reserved.
//

#import "UIApplication+AppVersion.h"

@implementation UIApplication (AppVersion)

#pragma mark - App Version
+(NSString*)appVersion
{
    return [[NSBundle mainBundle] objectForInfoDictionaryKey: @"CFBundleShortVersionString"];
}

+ (NSString*)build
{
    return [[NSBundle mainBundle] objectForInfoDictionaryKey: (NSString *)kCFBundleVersionKey];
}

+(NSString*)versionBuild
{
    
    
    NSString * version = [self appVersion];
    NSString * build = [self build];
    
    NSString * versionBuild = [NSString stringWithFormat: @"v%@", version];

    if (![version isEqualToString: build]) {
        versionBuild = [NSString stringWithFormat: @"%@(%@)", versionBuild, build];
    }
    return versionBuild;
}

@end

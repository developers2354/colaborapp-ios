//
//  UIApplication+AppVersion.h
//  Copyright © 2017 kokonutstudio. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIApplication (AppVersion)

+(NSString*)appVersion;
+(NSString*)build;
+(NSString*)versionBuild;

@end

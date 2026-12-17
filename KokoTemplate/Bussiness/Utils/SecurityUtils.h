//
//  SecurityUtils.h
//  KokoTemplate
//
//  Created by UP180 Enrique Martinez Gutierrez on 22/04/26.
//  Copyright © 2026 Coppel. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SecurityUtils : NSObject

+ (BOOL)isJailbroken;
+ (BOOL)isDeviceSecure;

@end

NS_ASSUME_NONNULL_END

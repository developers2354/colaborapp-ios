//
//  GeneralTimerWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 13/11/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface GeneralTimerWSFacade : NSObject
+ (void)metricsService:(NSString *)systemID seconds:(NSString *)seconds accessKey:(NSString *)accessKey successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end


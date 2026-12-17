//
//  StayHomeWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 23/04/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface StayHomeWSFacade : NSObject

+ (void)videoServices:(NSString *)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

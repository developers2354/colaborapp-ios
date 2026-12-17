//
//  VisionaryWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface VisionaryWSFacade : NSObject

+ (void)visionaryServices:(NSString *)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

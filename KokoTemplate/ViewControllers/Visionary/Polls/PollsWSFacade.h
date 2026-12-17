//
//  PollsWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface PollsWSFacade : NSObject

+ (void)pollsServices:(NSString *)employeNumber option:(NSString *)optionNumber answers:(NSMutableArray*)answers successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

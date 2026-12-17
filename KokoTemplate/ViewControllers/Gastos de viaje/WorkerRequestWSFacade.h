//
//  WorkerRequestWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 4/11/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WorkerRequestWSFacade : NSObject

+ (void)workersRequests:(NSString *)employeNumber option:(NSString *)optionNumber month:(NSString *)monthCode requestCode:(NSString *)requestCode controlCode:(NSString *)controlCode successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

NS_ASSUME_NONNULL_END

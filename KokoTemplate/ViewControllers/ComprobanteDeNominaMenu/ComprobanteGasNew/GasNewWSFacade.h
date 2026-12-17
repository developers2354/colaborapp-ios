//
//  GasNewWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 10/8/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GasNewWSFacade : NSObject

+(void) gasDetail:(UserPayrollRequest*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

NS_ASSUME_NONNULL_END

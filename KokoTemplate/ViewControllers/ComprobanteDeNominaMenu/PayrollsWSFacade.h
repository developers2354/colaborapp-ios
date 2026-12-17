//
//  PayrollsWSFacade.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "UserPayrollRequest.h"

@interface PayrollsWSFacade : NSObject

+(void) payrollUserList:(UserVO*)data request:(NSString *)requestNumber type:(NSString *)type successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+(void) nominaDetailForDate:(UserPayrollRequest*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

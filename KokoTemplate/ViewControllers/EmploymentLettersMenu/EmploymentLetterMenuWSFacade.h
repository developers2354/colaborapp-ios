//
//  EmploymentLetterMenuWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface EmploymentLetterMenuWSFacade : NSObject

+ (void)employmentLetterWithEmployeeNumber:(NSString *)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

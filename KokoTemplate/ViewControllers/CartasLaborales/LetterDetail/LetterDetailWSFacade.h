//
//  LetterDetailWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 7/31/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LetterDetailWSFacade : NSObject

+ (void)employmentLetterWithEmployeeNumber:(NSString *)number letterType:(NSString *)type successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

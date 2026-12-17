//
//  AdditionalsFacade.h
//  KokoTemplate
//
//  Created by Sergio on 01/03/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface AdditionalsFacade : NSObject

+ (void)additionalsService:(NSString *)number option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

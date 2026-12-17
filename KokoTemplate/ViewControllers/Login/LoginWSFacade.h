//
//  LoginWSFacade.h
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
//#import <recaptcha/recaptcha.h>
@interface LoginWSFacade : NSObject

+(void) loginUserWithData:(UserVO*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+(void) forgetPasswordCode:(NSString*)code RequesteNumber:(NSString*)requestNumber successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+(void) getData:(NSString *)token completionHandler:(void (^)(NSData *, NSError *))completionBlock;
@end

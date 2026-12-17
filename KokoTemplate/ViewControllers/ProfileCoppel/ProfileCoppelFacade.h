//
//  ProfileCoppelFacade.h
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ProfileCoppelFacade : NSObject
+ (void)profileInfoAndLogOut:(NSString *)number mail:(NSString*)mail option:(int)option so_dispositivo:(NSNumber*)so_dispositivo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

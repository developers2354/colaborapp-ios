//
//  FirebaseRC.h
//  KokoTemplate
//
//  Created by Sergio on 3/6/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
@import FirebaseRemoteConfig;

@interface FirebaseRC : NSObject

-(void)remoteConfigCall:(void (^)(NSError *))onCompleteBLock;
+ (NSString *)apiVersionForModule:(NSString *)moduleKey;
-(void)setListener;
@property (nonatomic, strong) FIRRemoteConfig *remoteConfig;

@end

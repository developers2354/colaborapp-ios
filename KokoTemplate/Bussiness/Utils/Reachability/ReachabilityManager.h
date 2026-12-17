//
//  ReachabilityManager.h
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ReachabilityManager : NSObject
@property(nonatomic, strong) Reachability *reachability;

+ (instancetype)sharedInstance;
-(void)setupReachability;
-(NetworkStatus) getStatus;
-(BOOL) isReachable;
@end

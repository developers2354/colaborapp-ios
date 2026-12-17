//
//  ReachabilityManager.m
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "ReachabilityManager.h"

@implementation ReachabilityManager
@synthesize reachability = _reachability;

+ (instancetype)sharedInstance
{
    static ReachabilityManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[ReachabilityManager alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedInstance;
}

-(void)setupReachability{
    _reachability = [Reachability reachabilityWithHostName:@"www.google.com"];
    [_reachability startNotifier];
}

-(NetworkStatus) getStatus{
    return [_reachability currentReachabilityStatus];
}

-(BOOL) isReachable{
    return [_reachability currentReachabilityStatus] != NotReachable;
}

@end

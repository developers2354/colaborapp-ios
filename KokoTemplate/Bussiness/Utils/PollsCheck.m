//
//  PollsCheck.m
//  KokoTemplate
//
//  Created by Sergio on 3/27/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "PollsCheck.h"

@implementation PollsCheck

-(BOOL)checkPolls {
    BOOL check = [[NSUserDefaults standardUserDefaults] boolForKey:@"CHECK_POLL"];
    return check;
}

@end

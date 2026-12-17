//
//  UserSingleton.m
//  KokoTemplate
//
//  Created by Christian on 28/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "UserSingleton.h"

@implementation UserSingleton

@synthesize user;
@synthesize currentMessage;
@synthesize legalsArray;
@synthesize externUrl;
@synthesize tutorialPages;
@synthesize welcomePages;
@synthesize tutorialBtnTitle;
@synthesize welcomeBtnTitle;
@synthesize tutorialBtnSkipTitle;
@synthesize welcomeBtnSkipTitle;
@synthesize welcomeTitle;
@synthesize tutorialTitle;
@synthesize mainMustOpenLogin;
@synthesize currentEmailForRecovery;

+ (id)sharedInstance{
    static UserSingleton *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (id)init {
    if (self = [super init]) {
        currentMessage = nil;
        user = [[UserVO alloc] init];
        externUrl = @"";
        tutorialBtnTitle = @"";
        welcomeBtnTitle = @"";
        tutorialBtnSkipTitle = @"";
        welcomeBtnSkipTitle = @"";
        tutorialTitle = @"";
        welcomeTitle = @"";
        mainMustOpenLogin = NO;
        currentEmailForRecovery = @"";
        legalsArray = [[NSMutableArray alloc] init];
        welcomePages = [[NSMutableArray alloc] init];
        tutorialPages = [[NSMutableArray alloc] init];
    }
    return self;
}

@end

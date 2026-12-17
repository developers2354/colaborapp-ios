//
//  UserSingleton.h
//  KokoTemplate
//
//  Created by Christian on 28/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SimplePersistance.h"
#import "LegalsVO.h"

@interface UserSingleton : NSObject{
    UserVO* user;
    AlertMessageVO* currentMessage;
    NSMutableArray* legalsArray;
    NSString* externUrl;
    NSMutableArray* tutorialPages;
    NSMutableArray* welcomePages;
    NSString *welcomeBtnTitle;
    NSString *welcomeBtnSkipTitle;
    NSString *tutorialBtnTitle;
    NSString *tutorialBtnSkipTitle;
    NSString *welcomeTitle;
    NSString *tutorialTitle;
    BOOL mainMustOpenLogin;
    NSString *currentEmailForRecovery;
}

@property (nonatomic, retain) UserVO* user;
@property (nonatomic, retain) AlertMessageVO* currentMessage;
@property (nonatomic, retain) NSMutableArray * legalsArray;
@property (nonatomic, retain) NSString * externUrl;
@property (nonatomic, retain) NSString * welcomeBtnTitle;
@property (nonatomic, retain) NSString * welcomeBtnSkipTitle;
@property (nonatomic, retain) NSString * tutorialBtnTitle;
@property (nonatomic, retain) NSString * tutorialBtnSkipTitle;
@property (nonatomic, retain) NSMutableArray *tutorialPages;
@property (nonatomic, retain) NSMutableArray *welcomePages;
@property (nonatomic, retain) NSString *welcomeTitle;
@property (nonatomic, retain) NSString *tutorialTitle;
@property (nonatomic) BOOL mainMustOpenLogin;
@property (nonatomic, retain) NSString *currentEmailForRecovery;

+ (id)sharedInstance;

@end

//
//  AppDelegate.h
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <FirebaseMessaging/FirebaseMessaging.h>
#import "PushNotificationData.h"
#import "AlertMessageVO.h"
#import "LoansSavingFoundViewController.h"
#import "GastosDeViajeViewController.h"
#import "ProfileCoppelFacade.h"
#import "ManagerRequestWSFacade.h"
#import "DashboardHolidayModuleViewController.h"
#import "WorkerHolidayDashboardViewController.h"
#import "DashboardHolidayModuleViewController.h"
#import "StayHomeViewController.h"
#import "VisionaryViewController.h"

#import "NoticesViewController.h"



@protocol PushNavigationDelegate <NSObject>
@required
-(void)openNavigation:(AlertMessageVO *)alert;
-(void)updatePush;
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate,FIRMessagingDelegate>

@property (strong, nonatomic) UIWindow *window;
@property (strong, nonatomic) UIViewController *viewController;
@property (strong, nonatomic) SWRevealViewController *revealController;
@property (strong, nonatomic) MenuViewController *menuViewController;
@property(nonatomic,weak)id <PushNavigationDelegate>delegateForNavigation;

@property (strong, nonatomic) NSString *URL_MAIN_VISIONARIOS;
//@property (strong, nonatomic) FIRDatabaseReference *ref;
@property(nonatomic, assign)Boolean loanSavingsOn;
@property(nonatomic, assign)Boolean travelExpensesOn;
@property(nonatomic, assign)Boolean holidaysOn;

+ (void)setCurrentViewController:(UIViewController *)viewController;

// Displays a blocking security alert and terminates the app
-(void)showSecurityAlert:(NSString *)title message:(NSString *)message;
@end


//
//  LogOutHelper.m
//  KokoTemplate
//
//  Created by Sergio on 10/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LogOutHelper.h"

@implementation LogOutHelper

-(void)logOutNavigation:(UINavigationController*)navigation {
    [self singOff];
    SWRevealViewController *revealController = [navigation revealViewController];
    UINavigationController *navigationViewController = nil;
    LoginViewController *contentView = [[LoginViewController alloc]initWithNibName:@"LoginViewController" bundle:[NSBundle mainBundle]];
    navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
    [navigationViewController setNavigationBarHidden:YES];
    
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

-(void)backNavigationForMenu:(UINavigationController*)navigation {
    SWRevealViewController *revealController = [navigation revealViewController];
    UINavigationController *navigationViewController = nil;
    
    DashboardViewController *dashBoard = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
    navigationViewController = [[UINavigationController alloc]initWithRootViewController:dashBoard];
    [navigationViewController setNavigationBarHidden:YES];
    dashBoard.checkFromMenu = YES;
    //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

#pragma mark - Logout
-(void)singOff{
    RealmFacade *rlm = [RealmFacade sharedInstance];
    [rlm deleteAllSectionItems];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"CHECK_POLL"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [SimplePersistance resetColaborador];
}

@end

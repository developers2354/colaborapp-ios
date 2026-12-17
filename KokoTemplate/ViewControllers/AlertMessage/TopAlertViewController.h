//
//  TopAlertViewController.h
//  KokoTemplate
//
//  Created by Christian on 19/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM( NSInteger, MiniAlertState)
{
    // Ok State
    miniAlertOk,
    // Error state
    miniAlertError,
    // Warning state
    miniAlertWarning,
    // Normal state
    miniAlertNormal,
};

@interface TopAlertViewController : UIViewController
-(void) setAlertState:(MiniAlertState)newState;
-(void)openInView:(UIViewController*)controller;
@end

//
//  ViewController.h
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <FirebaseRemoteConfig/FIRRemoteConfig.h>

@interface ViewController : UIViewController<SWRevealViewControllerDelegate>
@property (nonatomic, strong) FIRRemoteConfig *remoteConfig;

@end


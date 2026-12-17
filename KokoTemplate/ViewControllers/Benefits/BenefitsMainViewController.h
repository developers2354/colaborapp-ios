//
//  BenefitsMainViewController.h
//  KokoTemplate
//
//  Created by Sergio on 10/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AlertBenefitsViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface BenefitsMainViewController : UIViewController <AlertBenefitsDelegate, CLLocationManagerDelegate, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, SWRevealViewControllerDelegate, PollsViewControllerProtocol, DeskChatViewControllerDelegate>

@property (nonatomic,retain) CLLocationManager *locationManager;

@end

NS_ASSUME_NONNULL_END

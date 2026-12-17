//
//  AdditionalDaysViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/17/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ManagerHolidayVO.h"
#import "AdditionalDaysModalViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdditionalDaysViewController : UIViewController <AdditionalDaysModalDelegate, DeskChatViewControllerDelegate>

@property (strong, nonatomic) ManagerHolidayVO *workerVO;

@end

NS_ASSUME_NONNULL_END

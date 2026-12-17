//
//  HolidayStatusViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/2/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkerHolidayDatesVO.h"
NS_ASSUME_NONNULL_BEGIN

@interface HolidayStatusViewController : UIViewController <DeskChatViewControllerDelegate>

@property (strong, nonatomic) WorkerHolidayDatesVO *workerVO;

@end

NS_ASSUME_NONNULL_END

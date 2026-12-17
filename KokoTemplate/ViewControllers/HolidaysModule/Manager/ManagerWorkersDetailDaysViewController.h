//
//  ManagerWorkersDetailDaysViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/19/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ManagerHolidayVO.h"
#import "ManagerWorkerCalendarViewController.h"
#import "CommentModalViewController.h"
#import "HolidayDatesTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerWorkersDetailDaysViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, MnagerWorkerCalendarViewControllerDelegate, ManagerCommentModalDelegate, HolidayDatesTableViewCellDelegate, DeskChatViewControllerDelegate>

@property (strong, nonatomic) ManagerHolidayVO *workerVO;

@end

NS_ASSUME_NONNULL_END

//
//  WorkerHolidayDashboardViewController.h
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkerCalendarViewController.h"
#import "HolidayDatesTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface WorkerHolidayDashboardViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, SWRevealViewControllerDelegate, UITableViewDelegate, UITableViewDataSource, WorkerCalendarViewControllerDelegate, HolidayDatesTableViewCellDelegate, PollsViewControllerProtocol, DeskChatViewControllerDelegate>
@property (nonatomic) BOOL fromManagerOptions;
@end

NS_ASSUME_NONNULL_END

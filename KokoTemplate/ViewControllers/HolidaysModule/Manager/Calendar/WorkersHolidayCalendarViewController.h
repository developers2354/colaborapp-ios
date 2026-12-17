//
//  WorkersHolidayCalendarViewController.h
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ManagerHolidayVO.h"
#import "ManagerWorkerCalendarViewController.h"
#import "CommentModalViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface WorkersHolidayCalendarViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, MnagerWorkerCalendarViewControllerDelegate, ManagerCommentModalDelegate, DeskChatViewControllerDelegate>

@property (strong, nonatomic) ManagerHolidayVO *workerVO;
@property (nonatomic) NSMutableArray *duplicateItems;
@property (nonatomic) NSMutableArray *datesAllItems;
@property (strong, nonatomic) NSDate *dateSelected;
@property (strong, nonatomic) NSString *monthStringActual;
@property (strong, nonatomic) NSString *yearStringActual;

@end

NS_ASSUME_NONNULL_END

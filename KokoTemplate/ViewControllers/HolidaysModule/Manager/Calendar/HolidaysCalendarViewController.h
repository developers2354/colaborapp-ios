//
//  HolidaysCalendarViewController.h
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkerHolidayDatesVO.h"
#import "ManagerHolidayVO.h"
#import "ManagerWorkerCalendarViewController.h"
#import "CommentModalViewController.h"
#import "WorkerHolidayVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface HolidaysCalendarViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, MnagerWorkerCalendarViewControllerDelegate, ManagerCommentModalDelegate, DeskChatViewControllerDelegate>
@property (strong, nonatomic) WorkerHolidayDatesVO *workerVO;
@property (strong, nonatomic) WorkerHolidayVO *completeWorkerVO;
@property (strong, nonatomic) ManagerHolidayVO *workerNumberVO;
@property (nonatomic) NSMutableArray *listItems;
@property (nonatomic) NSMutableArray *duplicateItems;
@property (nonatomic) NSMutableArray *datesAllItems;
@property (nonatomic) NSMutableArray *duplicateItemsAll;
@property (strong, nonatomic) NSString *messageSend;
@property (strong, nonatomic) NSString *desConfig;
@property (strong, nonatomic) NSString *instructionsMessage;

@end

NS_ASSUME_NONNULL_END

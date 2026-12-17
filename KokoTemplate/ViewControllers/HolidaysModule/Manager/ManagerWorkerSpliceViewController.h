//
//  ManagerWorkerSpliceViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ManagerHolidayVO.h"
#import "WorkerHolidayVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerWorkerSpliceViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DeskChatViewControllerDelegate>

@property (strong, nonatomic) ManagerHolidayVO *workerVO;
@property (strong, nonatomic) NSString *datesString;
@property (strong, nonatomic) WorkerHolidayVO *infoVO;
@property (nonatomic) BOOL marcaOn;
@property (nonatomic, assign) long long iduFolio;

@end

NS_ASSUME_NONNULL_END

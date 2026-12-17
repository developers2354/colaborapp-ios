//
//  RequestForExpensesViewController.h
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkerRequestVO.h"
#import "ControlDetailShortViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface RequestForExpensesViewController : UIViewController <UITextViewDelegate, UITableViewDelegate, UITableViewDataSource, ControlDetailShortEditDelegate, DeskChatViewControllerDelegate>

@property (nonatomic, weak) NSString *requestCode;
@property (nonatomic, weak) NSString *option;
@property (nonatomic, weak) NSString *control;
@property (nonatomic, weak) NSString *pending;
@property (nonatomic, assign) int status;
@property (strong, nonatomic) WorkerRequestVO *workerVO;
@property (nonatomic, strong) UIColor *colorTextBackground;
@property (nonatomic, strong) UIColor *colorText;
@property (nonatomic) BOOL fromWorker;
@property (nonatomic) BOOL workerFlow;
@property (nonatomic) BOOL payout;
@property (nonatomic) BOOL isControlManager;

@end

NS_ASSUME_NONNULL_END

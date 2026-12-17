//
//  DetailNoticesViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NoticesVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface DetailNoticesViewController : UIViewController <UITextViewDelegate, DeskChatViewControllerDelegate>
@property (strong, nonatomic) NoticesVO *noticeVO;
@property (strong, nonatomic) NSString *accessOption;

@end

NS_ASSUME_NONNULL_END

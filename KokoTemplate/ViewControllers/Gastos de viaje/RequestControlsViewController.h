//
//  RequestControlsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/29/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RequestControlsViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, SWRevealViewControllerDelegate,WorkTimeOptionsViewControllerDelegate, UITextFieldDelegate, PollsViewControllerProtocol, DeskChatViewControllerDelegate>

@property (nonatomic) BOOL fromRequestAuthorization;
@property (nonatomic) BOOL fromManagerAuto;
@property (nonatomic) BOOL fromPush;
@property (nonatomic) BOOL fromManagerOptions;

@end

NS_ASSUME_NONNULL_END

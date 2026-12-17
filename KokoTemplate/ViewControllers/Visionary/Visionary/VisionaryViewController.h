//
//  VisionaryViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface VisionaryViewController : UIViewController <SWRevealViewControllerDelegate, UITableViewDelegate, UITableViewDataSource, PollsViewControllerProtocol, DeskChatViewControllerDelegate>
@property (strong, nonatomic) NSString *accessOption;

@end

NS_ASSUME_NONNULL_END

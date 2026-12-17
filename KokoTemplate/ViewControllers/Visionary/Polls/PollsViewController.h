//
//  PollsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DeskChatViewController.h"

@protocol PollsViewControllerProtocol <NSObject>

@optional
-(void)changePollUI;
@end

@interface PollsViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DeskChatViewControllerDelegate>
@property(nonatomic,weak)id <PollsViewControllerProtocol>delegate;

@end

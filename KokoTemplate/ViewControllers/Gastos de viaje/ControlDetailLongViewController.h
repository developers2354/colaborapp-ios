//
//  ControlDetailLongViewController.h
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ControlDetailLongViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DeskChatViewControllerDelegate>
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *detailTableViewLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *detailTableViewTraillingConstraint;
@property (nonatomic) NSMutableDictionary *data;

@end

NS_ASSUME_NONNULL_END

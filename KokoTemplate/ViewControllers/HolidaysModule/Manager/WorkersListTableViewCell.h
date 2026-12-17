//
//  WorkersListTableViewCell.h
//  KokoTemplate
//
//  Created by SNAKE on 7/14/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface WorkersListTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *workersProfileImage;
@property (weak, nonatomic) IBOutlet UILabel *workersNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *markLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateIniLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateFinLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateDaysIniLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateDaysFinLabel;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *workersNameTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *statusLabelWidthConstraint;

-(void)setMarkColor:(int)value;
-(void)showDates;

@end

NS_ASSUME_NONNULL_END

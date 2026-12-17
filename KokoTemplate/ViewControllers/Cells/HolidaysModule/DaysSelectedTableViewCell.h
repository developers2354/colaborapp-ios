//
//  DaysSelectedTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 7/2/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol DaysSelectedTableViewCellDelegate <NSObject>
@optional
-(void)switchDays:(NSString*)daysSwitch;
@end

@interface DaysSelectedTableViewCell : UITableViewCell
@property(nonatomic,weak)id <DaysSelectedTableViewCellDelegate>delegate;
@property (weak, nonatomic) IBOutlet UILabel *dayNumberLabel;
@property (weak, nonatomic) IBOutlet UISwitch *swtichHalfDay;
@property (weak, nonatomic) IBOutlet UILabel *monthLabel;
@property (weak, nonatomic) IBOutlet UILabel *halfDayLabel;

@end

NS_ASSUME_NONNULL_END

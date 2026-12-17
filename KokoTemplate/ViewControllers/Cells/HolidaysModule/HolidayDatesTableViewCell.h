//
//  HolidayDatesTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 6/28/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol HolidayDatesTableViewCellDelegate <NSObject>
@optional
-(void)calendarNavigation:(NSString*)indexString;
-(void)checkCalendar:(NSString*)indexString;
@end

@interface HolidayDatesTableViewCell : UITableViewCell
@property(nonatomic,weak)id <HolidayDatesTableViewCellDelegate>delegate;
@property (weak, nonatomic) IBOutlet UIImageView *selectImage;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
@property (weak, nonatomic) IBOutlet UIButton *infoButton;

@property (weak, nonatomic) IBOutlet UILabel *startDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *endDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *markLabel;
@property (weak, nonatomic) IBOutlet UIButton *proposeDaysButton;

@end

NS_ASSUME_NONNULL_END

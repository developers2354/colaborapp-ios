//
//  HolidayDatesTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 6/28/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "HolidayDatesTableViewCell.h"

@implementation HolidayDatesTableViewCell
@synthesize delegate;

- (void)awakeFromNib {
    [super awakeFromNib];
    _markLabel.clipsToBounds = YES;
    _markLabel.layer.cornerRadius = _markLabel.frame.size.width/2;
    // Initialization code
    if (IS_IPHONE_5) {
        UIFont *font = _statusLabel.font;
        _statusLabel.font = [font fontWithSize:10.5];
    }
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    CGSize yourLabelSize = [_statusLabel.text sizeWithAttributes:@{NSFontAttributeName : [UIFont fontWithName:_statusLabel.font.fontName size:_statusLabel.font.pointSize]}];

    CGRect mainframe = _statusLabel.frame;
    mainframe.size.width =  yourLabelSize.width + 20;
    _statusLabel.frame = mainframe;
    _statusLabel.clipsToBounds = YES;
}

- (IBAction)infoAction:(id)sender {
    [delegate calendarNavigation:[NSString stringWithFormat:@"%ld", (long)_infoButton.tag]];
}

- (IBAction)propouseAction:(id)sender {
    [delegate checkCalendar:[NSString stringWithFormat:@"%ld", (long)_proposeDaysButton.tag]];
}

@end

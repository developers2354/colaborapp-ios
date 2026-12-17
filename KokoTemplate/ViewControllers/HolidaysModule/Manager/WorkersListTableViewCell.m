//
//  WorkersListTableViewCell.m
//  KokoTemplate
//
//  Created by SNAKE on 7/14/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkersListTableViewCell.h"

@implementation WorkersListTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    _workersProfileImage.clipsToBounds = YES;
    _markLabel.clipsToBounds = YES;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _workersProfileImage.layer.cornerRadius = _workersProfileImage.bounds.size.width / 2;
    _markLabel.layer.cornerRadius = _markLabel.bounds.size.width / 2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void)setMarkColor:(int)value {
    if (value == 0) {
        [_markLabel setBackgroundColor:[UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0]];
    } else {
        [_markLabel setBackgroundColor:[UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0]];
    }
}

-(void)showDates {
    [_dateIniLabel setHidden:NO];
    [_dateFinLabel setHidden:NO];
    [_dateDaysIniLabel setHidden:NO];
    [_dateDaysFinLabel setHidden:NO];
}

@end

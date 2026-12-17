//
//  DetailRequestLongTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "DetailRequestLongTableViewCell.h"

@implementation DetailRequestLongTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    if (IS_IPHONE_5) {
        UIFont *font = _autorizedAmmountLabel.font;
        _concepLabel.font = [font fontWithSize:10];
        _autorizedAmmountLabel.font = [font fontWithSize:10];
        _checkedAmmountLabel.font = [font fontWithSize:10];
        _missingAmmountLabel.font = [font fontWithSize:10];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

//
//  DetailRequestShortTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "DetailRequestShortTableViewCell.h"

@implementation DetailRequestShortTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    if (IS_IPHONE_5) {
        UIFont *font = _ammountLabel.font;
        _ammountLabel.font = [font fontWithSize:10];
        _conceptLabel.font = [font fontWithSize:10];
        _ammountTextField.font = [font fontWithSize:10];
    }
    _ammountTextFieldWidth.constant = 0;
  
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void)editModeOn:(BOOL)On {
    if (On != YES) {
        _ammountTextFieldWidth.constant = 0;
    } else {
        _ammountTextFieldWidth.constant = 106;
    }
}



@end

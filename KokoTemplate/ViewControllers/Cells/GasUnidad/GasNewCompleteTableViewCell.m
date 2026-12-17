//
//  GasNewCompleteTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 10/8/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "GasNewCompleteTableViewCell.h"

@implementation GasNewCompleteTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    if (IS_IPHONE_5) {
        _arrowImageLeftConstraint.constant = 19;
        _ticketLeftConstraint.constant = 5;
        
        UIFont *font = _provedoorAmmountLabel.font;
        _provedoorAmmountLabel.font = [font fontWithSize:12];
        _facturaAmmountLabel.font = [font fontWithSize:12];
        _ciudadNamLabel.font = [font fontWithSize:12];
        _dateLabel.font = [font fontWithSize:12];
        _importeAmmountLabel.font = [font fontWithSize:12];
        
        UIFont *fontHeader = _ticketNumberLabel.font;
        _ticketNumberLabel.font = [fontHeader fontWithSize:12];
        _ticketDateNumberLabel.font = [fontHeader fontWithSize:12];
        
        UIFont *fontValue = _totalValueLabel.font;
        _totalValueLabel.font = [fontValue fontWithSize:14];
    } else if (IS_IPHONE_6P) {
        _ticketLeftConstraint.constant = 60;
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


@end

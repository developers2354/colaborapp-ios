//
//  FAQTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 25/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "FAQTableViewCell.h"

@implementation FAQTableViewCell
@synthesize lblTitle;
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.selectionStyle = UITableViewCellSelectionStyleNone;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

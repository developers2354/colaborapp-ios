//
//  MenuTableViewCell.m
//  KokoTemplate
//
//  Created by Christian on 30/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "MenuTableViewCell.h"

@implementation MenuTableViewCell
@synthesize lblTitle;
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    // Configure the view for the selected state
}

@end

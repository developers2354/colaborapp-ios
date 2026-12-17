//
//  AdressContactTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "AdressContactTableViewCell.h"

@implementation AdressContactTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    [self.contactTitleLabel setBackgroundColor:[UIColor clearColor]];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

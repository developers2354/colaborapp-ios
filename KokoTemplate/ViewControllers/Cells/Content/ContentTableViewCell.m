//
//  ContentTableViewCell.m
//  KokoTemplate
//
//  Created by Christian on 18/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "ContentTableViewCell.h"

@implementation ContentTableViewCell
@synthesize lblContentDate;
@synthesize lblContentDescription;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.layer.cornerRadius = self.frame.size.width / 2;
    [Styles setBorderAndShadow:self];
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.clipsToBounds = NO;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}

@end

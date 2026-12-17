//
//  CuponTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 03/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "CuponTableViewCell.h"

@implementation CuponTableViewCell

@synthesize lblDiscount;
@synthesize imgPlace;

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

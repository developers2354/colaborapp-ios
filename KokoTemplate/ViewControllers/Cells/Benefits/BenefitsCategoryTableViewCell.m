//
//  BenefitsCategoryTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 10/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BenefitsCategoryTableViewCell.h"

@implementation BenefitsCategoryTableViewCell
@synthesize contentView;

- (void)awakeFromNib {
    [super awakeFromNib];
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _benefitsImage.frame.size.width, 175)];
    CAGradientLayer *gradient = [CAGradientLayer layer];

    gradient.frame = view.bounds;
    gradient.colors = @[(id)[UIColor clearColor].CGColor, (id)[UIColor blackColor].CGColor];
//    [gradient setOpacity:0.3];
    [_benefitsImage.layer addSublayer:gradient];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

//
//  BeneficiaryRowTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 17/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BeneficiaryRowTableViewCell.h"

@implementation BeneficiaryRowTableViewCell{
    BOOL isSelected;
}

@synthesize btnSelect;
@synthesize lblBeneficiaryName;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    isSelected = NO;
    [self setButtonImage];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void) deSelectRow{
    isSelected = NO;
    [self setButtonImage];
}

-(void) selectRow{
    isSelected = YES;
    [self setButtonImage];
}

-(void) setButtonImage{
    if(isSelected){
        [btnSelect setImage:[UIImage imageNamed:@"icnSeleccionado"] forState:UIControlStateNormal];
    } else{
        [btnSelect setImage:[UIImage imageNamed:@"icnNoSeleccionado"] forState:UIControlStateNormal];
    }
}


@end

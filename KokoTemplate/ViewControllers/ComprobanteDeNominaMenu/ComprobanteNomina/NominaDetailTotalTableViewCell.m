//
//  NominaDetailTotalTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 9/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "NominaDetailTotalTableViewCell.h"

@implementation NominaDetailTotalTableViewCell
@synthesize totalLabel;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void) configureDetail:(NSString*)data{
    totalLabel.text = data;
}

@end

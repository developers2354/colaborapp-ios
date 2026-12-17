//
//  ContinueButtonTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 16/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "ContinueButtonTableViewCell.h"

@implementation ContinueButtonTableViewCell
@synthesize delegate;

- (void)awakeFromNib {
    [super awakeFromNib];
    _continueButton.layer.cornerRadius = 5;
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)continueAction:(id)sender {
    [delegate goNavigation];
}

@end

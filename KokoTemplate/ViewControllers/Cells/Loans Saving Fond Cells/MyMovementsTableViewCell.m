//
//  MyMovementsTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 21/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "MyMovementsTableViewCell.h"

@implementation MyMovementsTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.decriptionTextView.textContainerInset = UIEdgeInsetsZero;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

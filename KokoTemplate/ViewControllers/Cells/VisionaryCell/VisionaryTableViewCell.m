//
//  VisionaryTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 3/20/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "VisionaryTableViewCell.h"

@implementation VisionaryTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    _viewContainerView.layer.cornerRadius = _viewContainerView.bounds.size.height / 2;
    _updateLabel.layer.cornerRadius = _updateLabel.bounds.size.height / 2;
    _updateLabel.clipsToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

//
//  ResultImageTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 20/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "ResultImageTableViewCell.h"

@implementation ResultImageTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    [self.contentView setBackgroundColor:[UIColor clearColor]];
    [self setBackgroundColor:[UIColor clearColor]];
    self.backView.layer.borderWidth = 1;
    self.backView.layer.cornerRadius = 2;
    self.backView.layer.borderColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.15f].CGColor;
    self.backView.layer.masksToBounds = YES;
    
    self.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    self.layer.shadowOffset = CGSizeMake(1, 2);
    self.layer.shadowRadius = 0.5;
    self.layer.shadowOpacity = 0.5;
    self.layer.cornerRadius = 0;
    self.layer.masksToBounds = NO;
    self.contentView.clipsToBounds = NO;
    self.contentView.layer.masksToBounds = NO;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

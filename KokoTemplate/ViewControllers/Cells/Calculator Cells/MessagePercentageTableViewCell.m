//
//  MessagePercentageTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 08/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "MessagePercentageTableViewCell.h"

@implementation MessagePercentageTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    [self setBackgroundColor:[UIColor clearColor]];
    self.mainContentView.layer.borderWidth = 1;
    self.mainContentView.layer.cornerRadius = 6;
    self.mainContentView.layer.borderColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.15f].CGColor;
    self.mainContentView.layer.masksToBounds = YES;
    self.firstContentView.layer.cornerRadius = 6;
    self.secondContentView.layer.cornerRadius = 6;
    self.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    self.layer.shadowOffset = CGSizeMake(1, 3);
    self.layer.shadowRadius = 3.0;
    self.layer.shadowOpacity = 0.5;
    self.layer.cornerRadius = 6;
    self.layer.masksToBounds = NO;
    self.mainContentView.clipsToBounds = NO;
    self.mainContentView.layer.masksToBounds = NO;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

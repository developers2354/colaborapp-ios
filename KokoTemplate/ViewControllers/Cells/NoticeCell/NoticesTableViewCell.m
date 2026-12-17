//
//  NoticesTableViewCell.m
//  KokoTemplate
//
//  Created by Uriel on 20/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "NoticesTableViewCell.h"

@implementation NoticesTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    _noticeForNewLabel.layer.cornerRadius = _noticeForNewLabel.bounds.size.height / 2;
    _noticeForNewLabel.clipsToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end

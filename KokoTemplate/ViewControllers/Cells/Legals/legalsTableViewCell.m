//
//  legalsTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 1/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "legalsTableViewCell.h"

@implementation legalsTableViewCell
@synthesize titleCellLegalLabel;
@synthesize updateCellLegalLabel;
@synthesize titleAndImageViewBackground;
@synthesize imageCellLegal;
@synthesize webViewCellLegal;

- (void)awakeFromNib {
    [super awakeFromNib];
    [self setStyles];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void)setStyles {
    [webViewCellLegal.scrollView setZoomScale:0.263265];
    [Styles setLabelWith:titleCellLegalLabel Color:[Colors darkGrayColor] Font:[Fonts mainTitleFont]];
    [Styles setLabelWith:updateCellLegalLabel Color:[Colors grayColor]  Font:[Fonts fontWithName:@"System" size: 7]];
    [webViewCellLegal.scrollView setZoomScale:0.263265];
}

@end

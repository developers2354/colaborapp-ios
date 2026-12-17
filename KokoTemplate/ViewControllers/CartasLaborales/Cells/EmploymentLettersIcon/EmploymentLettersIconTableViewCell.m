//
//  EmploymentLettersIconTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "EmploymentLettersIconTableViewCell.h"

@implementation EmploymentLettersIconTableViewCell
@synthesize delegate;

- (void)awakeFromNib {
    [super awakeFromNib];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    [_tapView addGestureRecognizer:tapper];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

//Accion para el select image
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    [delegate selectImage:(int)sender.view.tag];
}

@end

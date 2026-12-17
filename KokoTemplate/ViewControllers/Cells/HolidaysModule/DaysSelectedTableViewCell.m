//
//  DaysSelectedTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 7/2/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "DaysSelectedTableViewCell.h"
#import <QuartzCore/QuartzCore.h>
#import "WorkerCalendarViewController.h"

@implementation DaysSelectedTableViewCell
@synthesize delegate;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    _dayNumberLabel.clipsToBounds = YES;
    //_dayNumberLabel.layer.borderColor = [UIColor colorNamed:@"Text Soft"].CGColor;
    _dayNumberLabel.layer.cornerRadius = _dayNumberLabel.frame.size.width/2;
    //_dayNumberLabel.layer.borderWidth = 2;
    
    if (IS_IPHONE_5) {
        UIFont *fontTitle = _halfDayLabel.font;
        _halfDayLabel.font = [fontTitle fontWithSize:9];
        _monthLabel.font = [fontTitle fontWithSize:9];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)switchAction:(id)sender {
    UISwitch *switchVar = (UISwitch*)sender;
    NSString *switchValue;
    //Change value on second switch
    if (switchVar.on == YES) {
        _dayNumberLabel.backgroundColor = [UIColor colorNamed:@"Primary"];
        //_dayNumberLabel.layer.borderColor = [UIColor colorNamed:@"Primary"].CGColor;
        [_dayNumberLabel setTextColor: [UIColor whiteColor]];
        [_halfDayLabel setTextColor:[UIColor colorNamed:@"Text_blanco"]];
        [_halfDayLabel setAlpha:1.0];
       // [_swtichHalfDay setThumbTintColor: [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1.0]];
        [_swtichHalfDay setAlpha:1.0];
        switchValue = @"YES";
    } else {
        _dayNumberLabel.backgroundColor =[UIColor colorNamed:@"Text Soft"];
        //_dayNumberLabel.layer.borderColor = [UIColor colorNamed:@"Text Soft"].CGColor;
        [_dayNumberLabel setTextColor: [UIColor whiteColor]];
        [_halfDayLabel setTextColor:[UIColor colorWithRed:(195/255.f) green:(192/255.f) blue:(196/255.f) alpha:1]];
       // [_swtichHalfDay setThumbTintColor: [UIColor colorWithRed:(191/255.f) green:(188/255.f) blue:(188/255.f) alpha:0.5]];
        [_halfDayLabel setAlpha:0.5];
        [_swtichHalfDay setAlpha:0.5];
        switchValue = @"NO";
    }
    
    NSString *position = [NSString stringWithFormat:@"%d", (int)_swtichHalfDay.tag];
    [delegate switchDays:[NSString stringWithFormat:@"%@;%@", switchValue, position]];
}


@end

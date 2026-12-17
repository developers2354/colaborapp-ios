//
//  FondoAhorroPayrollTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "FondoAhorroPayrollTableViewCell.h"

@implementation FondoAhorroPayrollTableViewCell{
    PayrollListDetailViewController *parentView;
}

@synthesize data;
@synthesize lblAmmount;
@synthesize lblTopDate;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void) setParentView:(PayrollListDetailViewController *) parent{
    parentView = parent;
}

-(void) configureCellWithData:(UserPayrollsVO *)payrollData{
    data = payrollData;
    //Format and setup
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    NSString * language = [[NSLocale preferredLanguages] firstObject];
    [dateFormatter setLocale:[NSLocale localeWithLocaleIdentifier:language]];

    dateFormatter.timeStyle = NSDateFormatterFullStyle;
    
    //Date from String
    [dateFormatter setDateFormat:@"dd-MM-yyyy"];
    NSDate *serviceDate = [dateFormatter dateFromString:data.sfechanomina];
    
    // String from Date with format
    [dateFormatter setDateFormat:@"dd MMMM yyyy"];
    NSString *formatedDate = [dateFormatter stringFromDate:serviceDate];
    
    //NSString *formatedDate = dateFormatter string
    lblTopDate.text = @"";
    lblAmmount.text = [formatedDate capitalizedStringWithLocale:dateFormatter.locale];
    
    [self layoutSubviews];
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

- (IBAction)OnSendMail:(id)sender {
    [parentView openAlertWithTextField:data];
}

- (IBAction)OnDownloadFile:(id)sender {
    [parentView OnDownloadFileWithData:data];
}


@end

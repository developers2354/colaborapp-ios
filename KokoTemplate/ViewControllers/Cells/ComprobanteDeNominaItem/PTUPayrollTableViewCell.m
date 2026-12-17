//
//  PTUPayrollTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PTUPayrollTableViewCell.h"

@implementation PTUPayrollTableViewCell{
    UserPayrollsVO *data;
    PayrollListDetailViewController *parentView;
}

@synthesize lblTopAmmount;
@synthesize lblTopDate;
@synthesize lblAguinaldoTitle;
@synthesize lblAguinaldoAmmount;
@synthesize lblIsrTitle;
@synthesize lblIsrAmmount;
@synthesize lblTotalAmmount;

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

-(void) configureWithData:(UserPayrollsVO*) payrollData{
    data = payrollData;
    lblTopDate.text = payrollData.sfechanomina;
    lblTopAmmount.text = payrollData.stotalapagar;
    [self layoutSubviews];
}

-(void) configureAguinaldoDetail:(FechasAguinaldoVO*) data{
//    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
//    [formatter setNumberStyle:NSNumberFormatterCurrencyStyle];
//    formatter.currencyCode = @"MXN";
//    long numberImporte = [data.importe integerValue];
//    numberImporte /= 100;
//    long numberTotalAPagar = [data.totalapagar integerValue];
//    numberTotalAPagar /= 100;
//    lblAguinaldoAmmount.text = [formatter stringFromNumber:[NSNumber numberWithInt:(int)numberImporte]];
//    lblAguinaldoTitle.text = [data.descripcionmovimiento stringByReplacingOccurrencesOfString:@" " withString:@""];
//    lblTotalAmmount.text = [formatter stringFromNumber:[NSNumber numberWithInt:(int)numberTotalAPagar]];
}

-(void) configureISRDetail:(FechasAguinaldoVO*) data{
//    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
//    [formatter setNumberStyle:NSNumberFormatterCurrencyStyle];
//    formatter.currencyCode = @"MXN";
//    long numberIsr = [data.importe integerValue];
//    numberIsr /= 100;
//    lblIsrTitle.text = [data.descripcionmovimiento stringByReplacingOccurrencesOfString:@" " withString:@""];
//    lblIsrAmmount.text = [formatter stringFromNumber:[NSNumber numberWithInt:(int)numberIsr]];
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}


- (IBAction)OnEmailSend:(id)sender {
    [parentView openAlertWithTextField:data];
}

- (IBAction)OnDownload:(id)sender {
    [parentView OnDownloadFileWithData:data];
}


@end

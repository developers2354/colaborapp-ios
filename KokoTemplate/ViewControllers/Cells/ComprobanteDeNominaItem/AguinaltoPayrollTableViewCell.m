//
//  AguinaltoPayrollTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "AguinaltoPayrollTableViewCell.h"

@implementation AguinaltoPayrollTableViewCell{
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
    self.selectionStyle = UITableViewCellSelectionStyleNone;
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
    lblAguinaldoAmmount.text = data.importe2;
    lblAguinaldoTitle.text = [data.descripcionmovimiento stringByReplacingOccurrencesOfString:@" " withString:@""];
    lblTotalAmmount.text = data.totalapagar2;
}

-(void) configureISRDetail:(FechasAguinaldoVO*) data{
    lblIsrTitle.text = [data.descripcionmovimiento stringByReplacingOccurrencesOfString:@" " withString:@""];
    lblIsrAmmount.text = data.importe2;
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}


- (IBAction)OnMailSend:(id)sender {
    [parentView openAlertWithTextField:data];
}

- (IBAction)OnDownloadFile:(id)sender {
    [parentView OnDownloadFileWithData:data];
}


@end

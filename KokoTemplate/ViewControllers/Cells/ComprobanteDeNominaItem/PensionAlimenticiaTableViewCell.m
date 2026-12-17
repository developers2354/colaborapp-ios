//
//  PensionAlimenticiaTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PensionAlimenticiaTableViewCell.h"

@implementation PensionAlimenticiaTableViewCell{
    UserPayrollsVO *data;
    PayrollListDetailViewController *parentView;
}

@synthesize lblTopAmmount;
@synthesize lblTopDate;

@synthesize lblBaseRetentionTitle;
@synthesize lblBaseRetentionAmmount;

@synthesize lblPercentageTitle;
@synthesize lblPercentageAmmount;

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

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

-(void) configureDetail:(FechasPensionesVO *) data{
    lblBaseRetentionAmmount.text = data.baseretencion;
    lblPercentageAmmount.text = [NSString stringWithFormat:@"%@", data.porcentaje];
    lblTotalAmmount.text = data.retencionpension;
}

- (IBAction)OnSendEmail:(id)sender {
    [parentView openAlertWithTextField:data];
}

- (IBAction)OnDownloadFile:(id)sender {
    [parentView OnDownloadFileWithData:data];
}


@end

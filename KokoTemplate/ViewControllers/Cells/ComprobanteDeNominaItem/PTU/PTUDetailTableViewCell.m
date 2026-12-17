//
//  PTUDetailTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 10/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PTUDetailTableViewCell.h"

@implementation PTUDetailTableViewCell {
    UserPayrollsVO *data;
    PayrollListDetailViewController *parentView;
    UITapGestureRecognizer *ingresoGesture;
    UITapGestureRecognizer *egresoGesture;
    BOOL isSelectedIngresos;
    BOOL isSelectedEgresos;
    BOOL isrExist;
    BOOL liqExist;
}


@synthesize lblTopAmmount;
@synthesize lblTopDate;

@synthesize repartoUtilidadesAmmountLabel;
@synthesize liqAmmountLabel;
@synthesize isrAmmountLabel;
@synthesize totalIngresoAmmountLabel;
@synthesize totalEgresoAmmountLabel;
@synthesize netoAmmountLabel;

@synthesize repartoUtilLabel;
@synthesize liqLabel;
@synthesize isrLabel;
@synthesize netoLabel;

@synthesize liqHeightConstraint;
@synthesize liqAmmountHeightConstraint;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    if (IS_IPHONE_5) {
        UIFont *font = repartoUtilidadesAmmountLabel.font;
        repartoUtilidadesAmmountLabel.font = [font fontWithSize:12];
        liqAmmountLabel.font = [font fontWithSize:12];
        isrAmmountLabel.font = [font fontWithSize:12];
        totalIngresoAmmountLabel.font = [font fontWithSize:12];
        totalEgresoAmmountLabel.font = [font fontWithSize:12];
        
        repartoUtilLabel.font = [font fontWithSize:12];
        liqLabel.font = [font fontWithSize:12];
        isrLabel.font = [font fontWithSize:12];
        
        UIFont *fontBold = netoAmmountLabel.font;
        netoLabel.font = [fontBold fontWithSize:15];
        netoAmmountLabel.font = [fontBold fontWithSize:30];
    }
    [self startViewStyle];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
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

-(void) configurePTUTotal:(PTUDetailVO*) newData {
    netoAmmountLabel.text = [NSString stringWithFormat:@"%@",newData.totalapagar2];
    totalEgresoAmmountLabel.text = [NSString stringWithFormat:@"%@", newData.totalegresos2];
    totalIngresoAmmountLabel.text = [NSString stringWithFormat:@"%@", newData.totalingresos2];
}

-(void) configurePTUSecondBlock:(NSArray*) newData {
    for(int i = 0; i < newData.count;i++){
        PTUSecondBlockDetail *ingresoEgresoData = [Parser tryParseData:newData[i] toObjectOfClass:[PTUSecondBlockDetail class]];
        if ([ingresoEgresoData.descripcionmovimiento containsString:@"REPARTO UTILIDADES"]) {
            repartoUtilidadesAmmountLabel.text = [NSString stringWithFormat:@"%@",ingresoEgresoData.importe2];
        } else if ([ingresoEgresoData.descripcionmovimiento containsString:@"I.S.R."]) {
            isrExist = YES;
            isrAmmountLabel.text = [NSString stringWithFormat:@"%@",ingresoEgresoData.importe2];
        } else {
            liqExist = YES;
            liqAmmountLabel.text = [NSString stringWithFormat:@"%@",ingresoEgresoData.importe2];
        }
    }
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

- (IBAction)sendAction:(id)sender {
    [parentView openAlertWithTextField:data];
}

- (IBAction)downloadAction:(id)sender {
    [parentView OnDownloadFileWithData:data];
}

- (IBAction)ingresoAction:(id)sender {
    if (isSelectedIngresos == YES) {
        [repartoUtilLabel setHidden:NO];
        [repartoUtilidadesAmmountLabel setHidden:NO];
        _ingresoCompleteViewHeight.constant = 84;
        _ingresoButtonHeight.constant = 84;
        isSelectedIngresos = NO;
        [_ingresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowUp"]];
    } else {
        [repartoUtilLabel setHidden:YES];
        [repartoUtilidadesAmmountLabel setHidden:YES];
        _ingresoCompleteViewHeight.constant = 42;
        _ingresoButtonHeight.constant = 42;
        isSelectedIngresos = YES;
        [_ingresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
    }
}

- (IBAction)egresosAction:(id)sender {
    if (isSelectedEgresos == YES) {
        if (isrExist == YES) {
            [isrLabel setHidden:NO];
            [isrAmmountLabel setHidden:NO];
        }
        
        if (liqExist == YES) {
            [_liqViewLine setHidden:NO];
            [liqAmmountLabel setHidden:NO];
            [liqLabel setHidden:NO];
            _egresoButtonHeight.constant = 120;
            _egresoCompleteViewHeight.constant = 120;
        } else {
            liqHeightConstraint.constant = 0;
            liqAmmountHeightConstraint.constant = 0;
            _egresoButtonHeight.constant = 100;
            _egresoCompleteViewHeight.constant = 100;
        }
        isSelectedEgresos = NO;
        [_egresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowUp"]];
    } else {
        [liqLabel setHidden:YES];
        [isrLabel setHidden:YES];
        [_liqViewLine setHidden:YES];
        [liqAmmountLabel setHidden:YES];
        [isrAmmountLabel setHidden:YES];
        _egresoCompleteViewHeight.constant = 40;
        _egresoButtonHeight.constant = 40;
        isSelectedEgresos = YES;
        [_egresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
    }
}

-(void)startViewStyle {
    [repartoUtilLabel setHidden:YES];
    [repartoUtilidadesAmmountLabel setHidden:YES];
    _ingresoCompleteViewHeight.constant = 42;
    _ingresoButtonHeight.constant = 42;
    isSelectedIngresos = YES;
    [_ingresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
    
    [liqLabel setHidden:YES];
    [isrLabel setHidden:YES];
    [_liqViewLine setHidden:YES];
    [liqAmmountLabel setHidden:YES];
    [isrAmmountLabel setHidden:YES];
    _egresoCompleteViewHeight.constant = 40;
    _egresoButtonHeight.constant = 40;
    isSelectedEgresos = YES;
    [_egresoArrowImage setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
}

@end

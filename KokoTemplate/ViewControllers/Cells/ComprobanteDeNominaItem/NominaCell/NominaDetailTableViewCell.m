//
//  NominaDetailTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 9/19/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "NominaDetailTableViewCell.h"

@implementation NominaDetailTableViewCell
@synthesize lblDescription;
@synthesize lblAmmount;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
}

-(void) configureDetail:(DatosPensionIngresosEgresosVO*)data{
    lblDescription.text = data.cdescripcionmovimiento;
    lblAmmount.text = data.mimporte;
}



@end

//
//  ComprobanteDeNominaItemCollectionViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 06/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "ComprobanteDeNominaItemCollectionViewCell.h"

@implementation ComprobanteDeNominaItemCollectionViewCell

@synthesize lblTitle;
@synthesize IconImage;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)configureCell:(UserPayrollsVO*)data{
    lblTitle.text = data.sectionTitle;
    [Styles setLabelDashboardCell:lblTitle];
    [IconImage setImage:[UIImage imageNamed:data.imageName]];
}

@end

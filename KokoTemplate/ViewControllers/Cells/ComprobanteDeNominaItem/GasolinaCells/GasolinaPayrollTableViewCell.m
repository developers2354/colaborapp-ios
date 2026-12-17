//
//  GasolinaPayrollTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "GasolinaPayrollTableViewCell.h"

@implementation GasolinaPayrollTableViewCell{
    UserPayrollsVO *data;
    PayrollListDetailViewController *parentView;
    NSIndexPath *cellIndex;
    NSMutableArray *itemsData;
    NSMutableArray *arrayNewData;
    int baseHeight;
    
}

@synthesize lblTopDate;
@synthesize lblTopAmmount;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    itemsData = [[NSMutableArray alloc] init];
    arrayNewData = [[NSMutableArray alloc] init];
    baseHeight = 50;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}

-(void) configureWithData:(UserPayrollsVO*) payrollData{
    data = payrollData;
    lblTopDate.text = @"";
    lblTopAmmount.text = payrollData.sfechanominanombre2;
    [self layoutSubviews];
}

-(void) setParentView:(PayrollListDetailViewController *) parent andIndex:(NSIndexPath*) indexPath{
    parentView = parent;
    cellIndex = indexPath;
}

-(NSMutableArray*)getTotalItemsArray:(NSMutableArray *) detailData {
    for(int i = 0; i < detailData.count; i++){
        FechaGasolinaVO *item = detailData[i];
        [arrayNewData addObject:item.valen];
        [arrayNewData addObject:item.nombreproveedor];
        [arrayNewData addObject:item.factura];
        [arrayNewData addObject:item.numerociudad];
        [arrayNewData addObject:item.fecha_vale];
        [arrayNewData addObject:item.importe];
        [arrayNewData addObject:item.factor];
        [arrayNewData addObject:item.adicional];
    }
    return arrayNewData;
}

-(void) configureDetail:(NSMutableArray*) data{
    itemsData = data;
    for(int i = 0; i < data.count;i++){
        FechaGasolinaVO *item = itemsData[i];
        GasolinaValeItemViewController *itemView = [[GasolinaValeItemViewController alloc] initWithNibName:@"GasolinaValeItemViewController" bundle:[NSBundle mainBundle]];
        [itemView loadViewIfNeeded];
        [itemView configureWithDetail:item];
        itemView.view.frame = CGRectMake(0, baseHeight + (itemView.view.frame.size.height * i), self.frame.size.width, itemView.view.frame.size.height);
        [self.contentView addSubview:itemView.view];
        [self.contentView bringSubviewToFront:itemView.view];
    }
    [self layoutSubviews];
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

-(long) getHeightForThisRow{
    return baseHeight + (330*itemsData.count);
}

- (IBAction)OnShowDetail:(id)sender {
    [parentView GasolinaOnValeDetail:data];
}


@end

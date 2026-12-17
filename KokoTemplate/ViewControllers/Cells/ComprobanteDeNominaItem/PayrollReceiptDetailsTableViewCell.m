//
//  PayrollReceiptDetailsTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 02/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PayrollReceiptDetailsTableViewCell.h"

@implementation PayrollReceiptDetailsTableViewCell{
    DatosPensionVO *nominaArray;
    NSMutableArray *ingresosArray;
    NSMutableArray *egresosArray;
    long totalHeight;
    int baseHeight;
    YBHud *hud;
    PayrollListDetailViewController *parentView;
}

@synthesize data;
@synthesize lblAmmount;
@synthesize lblTopDate;


- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    ingresosArray = [[NSMutableArray alloc] init];
    egresosArray = [[NSMutableArray alloc] init];
    
    baseHeight = 50;
}

-(void) configureCellWithData:(UserPayrollsVO *)payrollData{
    
    
    data = payrollData;
    //Format and setup
    lblTopDate.text = [NSString stringWithFormat:@"- %@", data.sfechanomina];
    lblAmmount.text = data.stotalapagar;
    
    [self layoutSubviews];
}

-(NSMutableArray*)getArrayDataIngreso:(DatosPensionVO *) detailData {
    nominaArray = detailData;
    totalHeight = 0;
    for(int i = 0; i < detailData.IngresosEgresos.count; i++){
        DatosPensionIngresosEgresosVO *ingresoEgreso = detailData.IngresosEgresos[i];
        if([ingresoEgreso.cpercepciondeduccion isEqualToString:@"P"]){
            [ingresosArray addObject:ingresoEgreso];
        }
    }
    return ingresosArray;
}

-(NSMutableArray*)getArrayDataEngreso:(DatosPensionVO *) detailData {
    nominaArray = detailData;
    totalHeight = 0;
    for(int i = 0; i < detailData.IngresosEgresos.count; i++){
        DatosPensionIngresosEgresosVO *ingresoEgreso = detailData.IngresosEgresos[i];
        if([ingresoEgreso.cpercepciondeduccion isEqualToString:@"D"]){
            [egresosArray addObject:ingresoEgreso];
        }
    }
    
    return egresosArray;
}

-(NSString*)totalAmount:(DatosPensionVO *) detailData {
    return detailData.mtotalapagar;
}

-(void) configureNominaPayrollDetails:(DatosPensionVO *) detailData{
    nominaArray = detailData;
    totalHeight = 0;
    for(int i = 0; i < detailData.IngresosEgresos.count; i++){
        DatosPensionIngresosEgresosVO *ingresoEgreso = detailData.IngresosEgresos[i];
        if([ingresoEgreso.cpercepciondeduccion isEqualToString:@"P"]){
            [ingresosArray addObject:ingresoEgreso];
        }
    }
    for(int i = 0; i < detailData.IngresosEgresos.count; i++){
        DatosPensionIngresosEgresosVO *ingresoEgreso = detailData.IngresosEgresos[i];
        if([ingresoEgreso.cpercepciondeduccion isEqualToString:@"D"]){
            [egresosArray addObject:ingresoEgreso];
        }
    }
    
    
    for(int i = 0; i < ingresosArray.count; i++){
        if(i == 0){
            // HEADER INGRESOS
            NominaDetailHeaderViewController *header = [[NominaDetailHeaderViewController alloc] initWithNibName:@"NominaDetailHeaderViewController" bundle:[NSBundle mainBundle]];
            [header loadViewIfNeeded];
            [header configureDetail:ingresosArray[i]];
            header.view.frame = CGRectMake(0, baseHeight + totalHeight, self.frame.size.width, header.view.frame.size.height);
            [self.contentView addSubview:header.view];
            [self.contentView bringSubviewToFront:header.view];
            
            totalHeight += header.view.frame.size.height;
        } else{
            NominaDetailDataViewController *dataContainer = [[NominaDetailDataViewController alloc] initWithNibName:@"NominaDetailDataViewController" bundle:[NSBundle mainBundle]];
            [dataContainer loadViewIfNeeded];
            [dataContainer configureDetail:ingresosArray[i]];
            dataContainer.view.frame = CGRectMake(0, baseHeight + totalHeight, self.frame.size.width, dataContainer.view.frame.size.height);
            [self.contentView addSubview:dataContainer.view];
            [self.contentView bringSubviewToFront:dataContainer.view];
            totalHeight += dataContainer.view.frame.size.height;
        }
    }
    for(int i = 0; i < egresosArray.count; i++){
        if(i == 0){
            // HEADER EGRESOS
            NominaDetailHeaderViewController *header = [[NominaDetailHeaderViewController alloc] initWithNibName:@"NominaDetailHeaderViewController" bundle:[NSBundle mainBundle]];
            [header loadViewIfNeeded];
            [header configureDetail:egresosArray[i]];
            header.view.frame = CGRectMake(0, baseHeight + totalHeight, self.frame.size.width, header.view.frame.size.height);
            [self.contentView addSubview:header.view];
            [self.contentView bringSubviewToFront:header.view];
            totalHeight += header.view.frame.size.height;
        } else{
            NominaDetailDataViewController *dataContainer = [[NominaDetailDataViewController alloc] initWithNibName:@"NominaDetailDataViewController" bundle:[NSBundle mainBundle]];
            [dataContainer loadViewIfNeeded];
            [dataContainer configureDetail:egresosArray[i]];
            dataContainer.view.frame = CGRectMake(0, baseHeight + totalHeight, self.frame.size.width, dataContainer.view.frame.size.height);
            [self.contentView addSubview:dataContainer.view];
            [self.contentView bringSubviewToFront:dataContainer.view];
            totalHeight += dataContainer.view.frame.size.height;
        }
    }
    // TOTAL VIEW
    NominaDetailTotalViewController *totalView = [[NominaDetailTotalViewController alloc] initWithNibName:@"NominaDetailTotalViewController" bundle:[NSBundle mainBundle]];
    [totalView loadViewIfNeeded];
    [totalView configureDetail:detailData.mtotalapagar];
    totalView.view.frame = CGRectMake(0, baseHeight + totalHeight, self.frame.size.width, totalView.view.frame.size.height);
    [self.contentView addSubview:totalView.view];
    [self.contentView bringSubviewToFront:totalView.view];
    totalHeight += totalView.view.frame.size.height;
    
}

-(void) setParentView:(PayrollListDetailViewController *) parent{
    parentView = parent;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

-(long) getCurrentHeight{
    return 50 + totalHeight;
}

- (IBAction)OnSendMail:(id)sender {
    ////NSLog(@"CALLING PARENT");
    [parentView openAlertWithTextField:data];
}

- (IBAction)OnDownloadFile:(id)sender {
    [parentView OnDownloadFileWithData:data];
}


@end

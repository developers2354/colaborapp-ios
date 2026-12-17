//
//  PayrollReceiptDetailsTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 02/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DatosPensionIngresosEgresosVO.h"
#import "NominaDetailHeaderViewController.h"
#import "NominaDetailDataViewController.h"
#import "NominaDetailTotalViewController.h"
#import "PayrollsWSFacade.h"
#import "AlertWithTextFieldViewControllerViewController.h"
@class PayrollListDetailViewController;

@interface PayrollReceiptDetailsTableViewCell : UITableViewCell

@property(nonatomic, strong) UserPayrollsVO *data;
@property (nonatomic, strong) IBOutlet UILabel *lblAmmount;
@property (nonatomic, strong) IBOutlet UILabel *lblTopDate;


-(void) configureCellWithData:(UserPayrollsVO *)payrollData;
-(void) configureNominaPayrollDetails:(DatosPensionVO *) detailData;
-(long) getCurrentHeight;
-(void) setParentView:(PayrollListDetailViewController *) parent;
-(NSMutableArray*)getArrayDataIngreso:(DatosPensionVO *) detailData;
-(NSMutableArray*)getArrayDataEngreso:(DatosPensionVO *) detailData;
-(NSString*)totalAmount:(DatosPensionVO *) detailData;

@end

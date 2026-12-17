//
//  PayrollListDetailViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 02/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UserPayrollRequest.h"
#import "PayrollReceiptDetailsTableViewCell.h"
#import "FondoAhorroPayrollTableViewCell.h"
#import "GasolinaPayrollTableViewCell.h"
#import "PTUPayrollTableViewCell.h"
#import "PensionAlimenticiaTableViewCell.h"
#import "AguinaltoPayrollTableViewCell.h"
#import "DatosPensionIngresosEgresosVO.h"
#import "SimplePayrollDetailViewController.h"
#import "GasolinaDetailListViewController.h"
#import "SaveAndShowPDF.h"


@interface PayrollListDetailViewController : UIViewController<UITableViewDelegate, UITableViewDataSource, AlertWithTextFieldDelegate, UIDocumentInteractionControllerDelegate, DeskChatViewControllerDelegate>

@property (nonatomic, strong) UserPayrollsVO *receiptData;
@property (nonatomic, strong) IBOutlet UITableView *mainTable;
@property (nonatomic, strong) IBOutlet UIButton *backButton;

@property (nonatomic, strong) IBOutlet UILabel *mainTitle;
@property (nonatomic, strong) NSMutableArray *dataArray;
@property (nonatomic, strong) NSDictionary *beneficiarioData;

-(void) configureTableWithReceiptData:(UserPayrollsVO*) userData;
-(void) GasolinaOnValeDetail:(UserPayrollsVO*) data;
-(void) openAlertWithTextField:(UserPayrollsVO *) cPayrollData;
-(void) OnDownloadFileWithData:(UserPayrollsVO *) cPayrollData;
@end

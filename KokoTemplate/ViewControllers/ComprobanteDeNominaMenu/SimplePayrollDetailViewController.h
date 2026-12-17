//
//  SimplePayrollDetailViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FondoDeAhorroDetalleVO.h"
#import "FondoAhorroDetalleTableViewCell.h"
#import "GasolinaValeIndividualTableViewCell.h"
#import "GasolinaValeDetalleTableViewCell.h"
#import "SaveAndShowPDF.h"

@interface SimplePayrollDetailViewController : UIViewController<UITableViewDelegate, UITableViewDataSource, AlertWithTextFieldDelegate, UIDocumentInteractionControllerDelegate, DeskChatViewControllerDelegate>

@property (nonatomic, strong) UserPayrollsVO *payrollData;
@property (nonatomic, strong) UserPayrollsVO *receiptData;
@property (nonatomic, strong) IBOutlet UITableView *mainTable;
@property (nonatomic, strong) IBOutlet UIButton *backButton;
@property (nonatomic, strong) IBOutlet UILabel *mainTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblTopDate;
@property (weak, nonatomic) IBOutlet UIImageView *imgDownIndicator;


@end

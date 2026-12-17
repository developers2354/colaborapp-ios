//
//  PensionBeneficiarioListViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BeneficiaryRowTableViewCell.h"

@interface PensionBeneficiarioListViewController : UIViewController<UITableViewDelegate, UITableViewDataSource, DeskChatViewControllerDelegate>

@property (nonatomic, strong) NSMutableArray *dataArray;
@property (weak, nonatomic) IBOutlet UILabel *topTitle;
@property (weak, nonatomic) IBOutlet UILabel *beneficiaryNameInstructions;
@property (weak, nonatomic) IBOutlet UILabel *dataAdvisory;
@property (nonatomic, strong) IBOutlet UITableView *mainTable;
@property (nonatomic, strong) UserPayrollsVO *receiptData;
@property (weak, nonatomic) IBOutlet UIButton *btnNext;
@property (strong, nonatomic) NSArray *beneficiaryData;

@end

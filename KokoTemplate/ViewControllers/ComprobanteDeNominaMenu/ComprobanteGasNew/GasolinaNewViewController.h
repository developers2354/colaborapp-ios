//
//  GasolinaNewViewController.h
//  KokoTemplate
//
//  Created by Sergio on 10/4/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GasNewCompleteTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface GasolinaNewViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, AlertWithTextFieldDelegate, UIDocumentInteractionControllerDelegate, DeskChatViewControllerDelegate>

@property (nonatomic, strong) UserPayrollsVO *receiptData;
@property (nonatomic, strong) UserPayrollsVO *payrollData;

@end

NS_ASSUME_NONNULL_END

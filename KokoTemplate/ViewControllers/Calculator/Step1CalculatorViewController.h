//
//  Step1CalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalculatorDataTableViewCell.h"
#import "ContinueButtonTableViewCell.h"

@interface Step1CalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, CalculatorDataTableViewCellDelegate, ContinueButtonTableViewCellDelegate>


@end

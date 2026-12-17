//
//  Step2CalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DataFoundCalculatorInfoViewController.h"
#import "CalculatorVO.h"

@interface Step2CalculatorViewController : UIViewController <UITextFieldDelegate, DataFoundDelegate>
@property (strong, nonatomic) CalculatorVO *infoVO;
@property (strong, nonatomic) NSMutableArray *arrayData;
@property (strong, nonatomic) NSString *saveDate;

@end

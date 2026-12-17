//
//  Step4ResumeCalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OptionsMessageTableViewCell.h"
#import "RateCalculatorViewController.h"
#import "ContinueButtonTableViewCell.h"
#import "CalculatorVO.h"

@interface Step4ResumeCalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, OptionsMessageCellDelegate, RateCalculatorDelegate, ContinueButtonTableViewCellDelegate>
@property (strong, nonatomic) CalculatorVO *infoVO;
@property (strong, nonatomic) NSMutableArray *arrayData;
@property (nonatomic, assign) int ageValue;
@property (nonatomic, assign) int percentage;
@end

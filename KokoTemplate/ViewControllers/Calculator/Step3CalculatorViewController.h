//
//  Step3CalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "InformationModalCalculatorViewController.h"
#import "Customslider.h"
#import "CalculatorVO.h"
#import "RCEasyTipView.h"


@interface Step3CalculatorViewController : UIViewController <UIPickerViewDelegate, UIPickerViewDataSource, UITextFieldDelegate, InformationModalCalculatorDelegate, RCEasyTipViewDelegate, CustomSliderViewDelegate, InformationModalCalculatorDelegate>
@property (strong, nonatomic) CalculatorVO *infoVO;
@property (strong, nonatomic) NSMutableArray *arrayData;
@end

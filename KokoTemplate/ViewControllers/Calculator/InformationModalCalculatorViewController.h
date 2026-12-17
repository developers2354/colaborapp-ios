//
//  InformationModalCalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MoreInfoViewController.h"

@protocol InformationModalCalculatorDelegate <NSObject>
@optional
-(void)closeModal;
@end

@interface InformationModalCalculatorViewController : UIViewController <MoreInfoModalDelegate>

@property(nonatomic,weak)id <InformationModalCalculatorDelegate>delegate;
@property (nonatomic) BOOL checkOn;

@end

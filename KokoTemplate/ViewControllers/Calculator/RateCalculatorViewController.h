//
//  RateCalculatorViewController.h
//  KokoTemplate
//
//  Created by Sergio on 07/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol RateCalculatorDelegate <NSObject>
@optional
-(void)closeModal:(BOOL)value;
@end

@interface RateCalculatorViewController : UIViewController <UITextViewDelegate>
@property(nonatomic,weak)id <RateCalculatorDelegate>delegate;

@end

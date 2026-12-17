//
//  LetterSendViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AlertWithTextFieldViewControllerViewController.h"

@interface LetterSendViewController : UIViewController <AlertWithTextFieldDelegate, DeskChatViewControllerDelegate>

@property (nonatomic) NSMutableArray *kinderOptions;
@property (nonatomic) NSMutableDictionary *options;
@property (nonatomic) NSMutableDictionary *optionsDataFood;
@property (nonatomic) NSMutableDictionary *optionsDataSection;
@property (nonatomic) NSMutableDictionary *optionsDataWorkTime;
@property (nonatomic) NSMutableDictionary *optionsHolydayDays;
@property (nonatomic, weak) NSString *letterType;
@property (nonatomic, weak) NSString *letterName;

@end

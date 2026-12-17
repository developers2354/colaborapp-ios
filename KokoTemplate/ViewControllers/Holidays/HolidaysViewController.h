//
//  HolidaysViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalenderModalViewController.h"

@protocol HolidaysLetterDelegate <NSObject>
@optional
-(void)holidaysArray:(NSMutableDictionary*)days;
@end

@interface HolidaysViewController : UIViewController <CalenderModalViewControllerDelegate, DeskChatViewControllerDelegate>
@property(nonatomic,weak)id <HolidaysLetterDelegate>delegate;
@property (nonatomic) NSMutableArray *kinderOptions;
@property (nonatomic) NSMutableDictionary *options;
@property (nonatomic) NSMutableDictionary *optionsDataFood;
@property (nonatomic) NSMutableDictionary *optionsDataSection;
@property (nonatomic) NSMutableDictionary *optionsDataWorkTime;
@property (nonatomic, weak) NSString *letterType;
@property (nonatomic, weak) NSString *letterName;

@end

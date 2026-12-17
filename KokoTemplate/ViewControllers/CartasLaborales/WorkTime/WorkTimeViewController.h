//
//  WorkTimeViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkTimeOptionsViewController.h"

@protocol WorkTimeSelectDelegate <NSObject>
@optional
-(void)timeArray:(NSMutableDictionary*)time;
-(void)sectionArray:(NSMutableDictionary*)section;
-(void)foodArray:(NSMutableDictionary*)food;
@end

@interface WorkTimeViewController : UIViewController <WorkTimeOptionsViewControllerDelegate, DeskChatViewControllerDelegate>
@property(nonatomic,weak)id <WorkTimeSelectDelegate>delegate;
@property (nonatomic) NSMutableArray *kinderOptions;
@property (nonatomic) NSMutableDictionary *options;
@property (nonatomic) NSMutableArray *workOptions;
@property (nonatomic, weak) NSString *letterType;
@property (nonatomic, weak) NSString *letterName;

@end

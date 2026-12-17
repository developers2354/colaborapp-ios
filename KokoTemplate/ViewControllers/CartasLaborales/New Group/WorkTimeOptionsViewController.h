//
//  WorkTimeOptionsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 8/31/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol WorkTimeOptionsViewControllerDelegate <NSObject>
@optional
-(void)getOption:(NSString*)option idType:(int)idType;
-(void)getOption:(NSString*)option idState:(int)state idType:(int)idType;
@end

@interface WorkTimeOptionsViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>
@property(nonatomic,weak)id <WorkTimeOptionsViewControllerDelegate>delegate;
@property (nonatomic) NSMutableArray *options;
@property (nonatomic, assign) int idType;
@property (nonatomic, assign) BOOL fromBenefits;
@property (nonatomic, assign) BOOL fromSavings;
@property (nonatomic, assign) BOOL fromControl;
@property (nonatomic, assign) BOOL fromManagerList;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *optionsViewHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *optionsTableHeight;
-(void)restartView;

@end

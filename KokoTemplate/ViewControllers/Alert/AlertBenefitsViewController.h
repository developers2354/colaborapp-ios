//
//  AlertBenefitsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WorkTimeOptionsViewController.h"

@protocol AlertBenefitsDelegate <NSObject>
@optional
-(void)activeLocalization:(BOOL)type;
-(void)expireSession;
-(void)changeCityValues:(NSString*_Nullable)state numCity:(NSString*_Nullable)city nameCity:(NSString*_Nullable)name;
@end

NS_ASSUME_NONNULL_BEGIN

@interface AlertBenefitsViewController : UIViewController <WorkTimeOptionsViewControllerDelegate>
@property (nonatomic) BOOL changeCityBool;
@property(nonatomic,weak)id <AlertBenefitsDelegate>delegate;
@end

NS_ASSUME_NONNULL_END

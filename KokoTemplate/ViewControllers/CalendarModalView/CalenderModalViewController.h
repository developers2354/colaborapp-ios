//
//  CalenderModalViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/6/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol CalenderModalViewControllerDelegate <NSObject>
@optional
-(void)getDays:(NSString*)option idDay:(int)idDay;
-(void)getDays:(NSString*)option initialDate:(NSString*)initialDate idDay:(int)idDay;
@end

@interface CalenderModalViewController : UIViewController
@property(nonatomic,weak)id <CalenderModalViewControllerDelegate>delegate;
@property (nonatomic, assign) int idDay;
@property (nonatomic, weak) NSString *inOutDay;

@end

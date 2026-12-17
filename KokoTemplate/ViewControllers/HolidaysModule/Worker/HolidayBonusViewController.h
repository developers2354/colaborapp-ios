//
//  HolidayBonusViewController.h
//  KokoTemplate
//
//  Created by Sergio on 06/01/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol HolidayBonusViewControllerDelegate <NSObject>
@optional
-(void)reloadDate;
@end

@interface HolidayBonusViewController : UIViewController <UICollectionViewDelegate, UICollectionViewDataSource>
@property(nonatomic,weak)id <HolidayBonusViewControllerDelegate>delegate;

@end

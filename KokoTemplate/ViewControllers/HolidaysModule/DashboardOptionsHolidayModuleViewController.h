//
//  DashboardOptionsHolidayModuleViewController.h
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DashboardOptionsHolidayModuleViewController : UIViewController <UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>
@property (weak, nonatomic) IBOutlet UICollectionView *holidayOptionCollection;

@end

NS_ASSUME_NONNULL_END

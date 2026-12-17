//
//  DashboardHolidayModuleViewController.h
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DashboardHolidayModuleViewController : UIViewController <SWRevealViewControllerDelegate, PollsViewControllerProtocol, DeskChatViewControllerDelegate,  UICollectionViewDelegate, UICollectionViewDataSource>
@property (weak, nonatomic) IBOutlet UICollectionView *optionsCollection;

@end

NS_ASSUME_NONNULL_END

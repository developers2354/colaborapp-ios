//
//  ManagerOptionsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 5/20/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ManagerOptionsViewController : UIViewController <UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>
@property (nonatomic) BOOL fromPush;
@property (weak, nonatomic) IBOutlet UICollectionView *managerOptionsCollection;


@end

NS_ASSUME_NONNULL_END

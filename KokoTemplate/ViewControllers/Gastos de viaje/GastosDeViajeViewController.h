//
//  GastosDeViajeViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/29/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GastosDeViajeViewController : UIViewController <SWRevealViewControllerDelegate, PollsViewControllerProtocol, UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>
@property (nonatomic) BOOL fromPush;
@property (weak, nonatomic) IBOutlet UICollectionView *travelManagerCollection;

@end

NS_ASSUME_NONNULL_END

//
//  LoansSavingFoundViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/2/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface LoansSavingFoundViewController : UIViewController <SWRevealViewControllerDelegate, PollsViewControllerProtocol, UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *fondCollectionView;
@property (nonatomic) BOOL fromCalculator;


@end

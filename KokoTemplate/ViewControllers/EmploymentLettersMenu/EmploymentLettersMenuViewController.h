//
//  EmploymentLettersMenuViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface EmploymentLettersMenuViewController : UIViewController <SWRevealViewControllerDelegate, PollsViewControllerProtocol, UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>
@property (weak, nonatomic) IBOutlet UICollectionView *letterCollection;

@end

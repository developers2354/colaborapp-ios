//
//  DashboardViewController.h
//  KokoTemplate
//
//  Created by Erick on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PollsViewController.h"
#import "QRCodeReaderViewController.h"
#import "DeskChatViewController.h"

//@import Firebase;


@class VisionaryViewController;

@class AppDelegate;
@interface DashboardViewController : UIViewController<SWRevealViewControllerDelegate, UIScrollViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDragDelegate, UICollectionViewDropDelegate,PollsViewControllerProtocol, QRCodeReaderDelegate, DeskChatViewControllerDelegate> {
    AppDelegate *app;
}

@property (nonatomic) BOOL checkFromMenu;
@property (nonatomic) BOOL pushPolls;
@property (nonatomic, strong) IBOutlet UICollectionView *servicesCollection;

-(void) setInfoBanner;

@end

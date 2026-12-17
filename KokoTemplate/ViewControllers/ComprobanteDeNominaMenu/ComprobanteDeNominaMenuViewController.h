//
//  ComprobanteDeNominaMenuViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 06/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ComprobanteDeNominaItemCollectionViewCell.h"
#import "PayrollListDetailViewController.h"
#import "PayrollsWSFacade.h"
#import "PensionBeneficiarioListViewController.h"
#import "DeskChatViewController.h"

@class AppDelegate;
@interface ComprobanteDeNominaMenuViewController : UIViewController <SWRevealViewControllerDelegate, UICollectionViewDelegate, UICollectionViewDataSource, PollsViewControllerProtocol, DeskChatViewControllerDelegate> {
    AppDelegate *app;
}

@property(nonatomic, strong) IBOutlet UICollectionView *collectionView;
@property(nonatomic, strong) IBOutlet UIButton *btnMenu;
@property (weak, nonatomic) IBOutlet UIView *headerView;

@end

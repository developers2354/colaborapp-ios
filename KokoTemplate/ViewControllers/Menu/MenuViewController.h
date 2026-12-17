//
//  MenuViewController.h
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MenuTableViewCell.h"
#import "DashboardViewController.h"
#import "LegalsVO.h"
#import "QRCodeReaderViewController.h"




@interface MenuViewController : UIViewController<UITableViewDelegate, UITableViewDataSource, QRCodeReaderDelegate>

@end

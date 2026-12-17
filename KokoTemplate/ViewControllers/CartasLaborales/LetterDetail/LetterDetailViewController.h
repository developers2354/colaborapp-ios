//
//  LetterDetailViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SonNameViewController.h"
#import "WorkTimeViewController.h"
#import "HolidaysViewController.h"
#import "EmploymentLettersIconTableViewCell.h"

@interface LetterDetailViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, SonNameViewControllerDelegate, WorkTimeSelectDelegate, HolidaysLetterDelegate, EmploymentLettersIconTableViewCellDelegate>

@property (nonatomic, assign) int tipoCarta;
@property (strong, nonatomic) NSString *titleHeaderLabel;
@property (strong, nonatomic) NSString *message;
@property (nonatomic) NSMutableArray *menuItems;
@property (nonatomic) NSMutableArray *kinderGartenItems;
@property (nonatomic) NSMutableArray *workTimeItems;
@property (nonatomic) NSMutableDictionary *optionsData;

@end

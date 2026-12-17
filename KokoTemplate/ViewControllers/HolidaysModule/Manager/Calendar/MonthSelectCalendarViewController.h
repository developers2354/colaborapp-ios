//
//  MonthSelectCalendarViewController.h
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MonthSelectCalendarViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic) NSMutableArray *listItems;
@property (nonatomic) NSMutableArray *duplicateItems;
@property (nonatomic) NSMutableArray *datesAllItems;
@property (nonatomic) NSMutableArray *allUserItems;
@property (strong, nonatomic) NSDate *dateSelected;
@property (strong, nonatomic) NSString *monthStringActual;
@property (strong, nonatomic) NSString *yearStringActual;
@property (nonatomic) BOOL fromRequest;

@end

NS_ASSUME_NONNULL_END

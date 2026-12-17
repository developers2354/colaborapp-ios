//
//  WorkerCalendarViewController.h
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DaysSelectedTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@protocol WorkerCalendarViewControllerDelegate <NSObject>
@optional
-(void)selectedDates:(NSMutableDictionary*)dates;
-(void)halfDays:(NSMutableArray*)days;
-(void)completeDays:(NSMutableArray*)days;
@end


@interface WorkerCalendarViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DaysSelectedTableViewCellDelegate>
@property(nonatomic,weak)id <WorkerCalendarViewControllerDelegate>delegate;
@property (strong, nonatomic) NSString *instructionMessage;
@property (strong, nonatomic) NSString *numberOfDays;
@property (strong, nonatomic) NSString *mainNumberOfDays;
@property (nonatomic, assign) CGFloat availableDaysLimit;
// Fecha límite del tipo de vacaciones (o la más lejana si aún no elige tipo): el calendario no pasa de ella.
@property (strong, nonatomic, nullable) NSDate *maxLimitDate;
@property (strong, nonatomic) NSString *messageSend;
@property (nonatomic) NSArray *completeArray;
@property (nonatomic) NSArray *halfArray;
@property (strong, nonatomic) NSString *checkHalfDayUser;
@property (strong, nonatomic) NSString *messagekHalfDay;
@property (strong, nonatomic) NSString *buttonName;

@end

NS_ASSUME_NONNULL_END

//
//  ManagerWorkerCalendarViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DaysSelectedTableViewCell.h"

@protocol MnagerWorkerCalendarViewControllerDelegate <NSObject>
@optional
NS_ASSUME_NONNULL_BEGIN
-(void)selectedDates:(NSMutableDictionary*)dates;
NS_ASSUME_NONNULL_END
@end


NS_ASSUME_NONNULL_BEGIN

@interface ManagerWorkerCalendarViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DaysSelectedTableViewCellDelegate>

@property(nonatomic,weak)id <MnagerWorkerCalendarViewControllerDelegate>delegate;
@property (strong, nonatomic) NSString *instructionMessage;
@property (strong, nonatomic) NSString *numberOfDays;
@property (nonatomic, assign) CGFloat availableDaysLimit;
// Fecha límite del tipo de vacaciones elegido (o la más lejana al reagendar): el calendario no pasa de ella.
@property (strong, nonatomic, nullable) NSDate *maxLimitDate;
// Mensaje al intentar pasar de availableDaysLimit (al reagendar: días del periodo original).
@property (copy, nonatomic, nullable) NSString *exceedDaysMessage;
@property (nonatomic) BOOL fromEdit;
@property (nonatomic) BOOL halfDay;
@property (nonatomic)  NSMutableArray*datesArrayfromEdit;
// Reagendar: días de datesArrayfromEdit ("dd-MM-yyyy") que son medio día. Si se envía (aunque vacío) solo
// esos se precargan como medio día y se ignora halfDay; si es nil se usa halfDay como antes.
@property (strong, nonatomic, nullable) NSArray<NSString *> *halfDayDatesFromEdit;
@property (strong, nonatomic) NSString *iduFolio;
@property (strong, nonatomic) NSString *messageSend;
@property (strong, nonatomic) NSString *buttonName;

@end

NS_ASSUME_NONNULL_END

//
//  AdditionalDaysModalViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/17/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ManagerHolidayVO.h"
#import "WorkerHolidayVO.h"
NS_ASSUME_NONNULL_BEGIN

@protocol AdditionalDaysModalDelegate <NSObject>
@optional
-(void)closeModal;
// Se llama en lugar de closeModal cuando se agregaron días (delta capturado) para esperar el nuevo saldo.
-(void)additionalDaysAdded:(int)days;
@end

@interface AdditionalDaysModalViewController : UIViewController <UITextViewDelegate, UITableViewDelegate, UITableViewDataSource>

@property(nonatomic,weak)id <AdditionalDaysModalDelegate>delegate;
@property (strong, nonatomic) ManagerHolidayVO *workerVO;
@property (strong, nonatomic) WorkerHolidayVO *workerDates;

@end

NS_ASSUME_NONNULL_END

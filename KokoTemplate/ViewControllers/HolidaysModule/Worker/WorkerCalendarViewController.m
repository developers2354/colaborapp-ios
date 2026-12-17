//
//  WorkerCalendarViewController.m
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkerCalendarViewController.h"
#import <FSCalendar.h>
#import <QuartzCore/QuartzCore.h>
#import "DaysSelectedTableViewCell.h"
#import "FSCalendarCollectionView.h"
#define CELL_LIST_ID @"DaysSelectCell"

@interface WorkerCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance> {
    NSMutableArray *daysSelectedArray;
    NSMutableArray *daysPreSelectedArray;
    NSMutableArray *indexHalfDayArray;
    NSMutableArray *indexHalfPreDayArray;
    NSMutableArray *daysArray;
    NSMutableArray *daysConsecutiveArray;
    NSMutableArray *datesArray;
}

@property (weak, nonatomic) IBOutlet UIView *CalendarMainView;
@property (weak, nonatomic) IBOutlet UILabel *holidaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *selectHolidayLabel;
@property (weak, nonatomic) IBOutlet UIButton *configButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelMainButton;
@property (weak, nonatomic) IBOutlet UIButton *okMainButton;
@property (weak, nonatomic) IBOutlet FSCalendar *calendar;
@property (weak, nonatomic) IBOutlet UILabel *instructionLabel;

@property (strong, nonatomic) IBOutlet UIView *configDaysView;
@property (weak, nonatomic) IBOutlet UILabel *selectConfigDaysLabel;
@property (weak, nonatomic) IBOutlet UITableView *configDaysTableView;
@property (weak, nonatomic) IBOutlet UIButton *cancelConfigDaysButton;
@property (weak, nonatomic) IBOutlet UIButton *okConfigDaysButton;
@property (strong, nonatomic) NSString *selectDate;
@property (strong, nonatomic) NSString *selectDateValue;
@property (strong, nonatomic) NSString *todayDayString;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (weak, nonatomic) IBOutlet UIView *contentViewSelectedDays;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *contentViewHeight;
@property (nonatomic, assign) float generalCount;
@property (nonatomic, assign) float textValue;
@property (weak, nonatomic) IBOutlet UILabel *selectedDayTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *selectedDayConfigTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *fontMediumLabel;

@end

@implementation WorkerCalendarViewController
@synthesize delegate;

//CALENDARIO, CONFIGURACIONES Y LLENADO DE DIAS PREVIOS

- (void)viewDidLoad {
    [super viewDidLoad];
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    _generalCount = 0;
    _textValue = 0;
    [_calendar setLocale:locale];
    _instructionLabel.text = _instructionMessage;
    [_configButton setTitle:_buttonName forState:UIControlStateNormal];
    [_selectHolidayLabel setHidden:NO];
    _selectHolidayLabel.text = @"0 días";
    if (IS_IPHONE_5) {
        UIFont *fontTitle = _instructionLabel.font;
        _instructionLabel.font = [fontTitle fontWithSize:11];
        
        UIFont *font = _selectedDayTitleLabel.font;
        _selectedDayTitleLabel.font = [font fontWithSize:18];
        _selectedDayConfigTitleLabel.font = [font fontWithSize:18];
        _selectHolidayLabel.font = [font fontWithSize:18];
        _selectConfigDaysLabel.font = [font fontWithSize:18];
    }
    //    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _selectDate = [[NSString alloc] init];
    _selectDateValue = [[NSString alloc] init];
    _todayDayString = [[NSString alloc] init];
    daysSelectedArray = [[NSMutableArray alloc] init];
    indexHalfDayArray = [[NSMutableArray alloc] init];
    daysArray = [[NSMutableArray alloc] init];
    daysConsecutiveArray = [[NSMutableArray alloc] init];
    indexHalfPreDayArray = [[NSMutableArray alloc] init];
    datesArray = [[NSMutableArray alloc] init];
    daysPreSelectedArray = [[NSMutableArray alloc] init];
    _holidaysLabel.text = _numberOfDays;
    _calendar.dataSource = self;
    _calendar.delegate = self;
    _CalendarMainView.layer.cornerRadius = 5;
    _configDaysView.layer.cornerRadius = 5;
    _okMainButton.layer.cornerRadius = _okMainButton.frame.size.height / 2.0;
    _okMainButton.clipsToBounds = YES;
    _cancelMainButton.layer.cornerRadius = _cancelMainButton.frame.size.height / 2.0;
    _cancelMainButton.clipsToBounds = YES;
    _cancelConfigDaysButton.layer.cornerRadius = _cancelConfigDaysButton.frame.size.height / 2.0;
    _cancelConfigDaysButton.clipsToBounds = YES;
    _okConfigDaysButton.layer.cornerRadius = _okConfigDaysButton.frame.size.height / 2.0;
    _okConfigDaysButton.clipsToBounds = YES;
    UIFont *font = _selectHolidayLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _calendar.appearance.headerTitleFont = [font fontWithSize:14];
    _calendar.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendar.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendar.firstWeekday = 2;
    [_configDaysTableView setUserInteractionEnabled:YES];
    _configDaysTableView.delegate = self;
    _configDaysTableView.dataSource = self;
    _configDaysTableView.tableFooterView = [[UIView alloc] init];
//    NSDate *now = [NSDate date];
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDate *now = [cal dateByAddingUnit:NSCalendarUnitDay value:1 toDate:[NSDate date] options:0];
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:now];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:now];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:now];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
//    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
//    if ([idInOut isEqualToString:@"0"]) {
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
//    } else {
//        _todayDayString = _inOutDay;
//    }
//    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
//    [formatter setDateFormat:@"LLL"];
//    NSString *monthName = [formatter stringFromDate:now];
//    monthName = [monthName capitalizedString];
//    _dateLabel.text = [NSString stringWithFormat:@"%@, %@ %@", dayName, monthName, day];
//    if (IS_IPHONE_5) {
//        UIFont *font = _dateLabel.font;
//        _dateLabel.font = [font fontWithSize:26];
//    }
    _dateFormatter1.dateFormat = @"yyyy/MM/dd";
    if (_completeArray.count > 0) {
        daysSelectedArray = [NSMutableArray arrayWithArray:_completeArray];
        
        _generalCount  = _completeArray.count;
        
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
        [_selectHolidayLabel setHidden:NO];
    }
    
    if (_halfArray.count > 0) {
        indexHalfDayArray = [NSMutableArray arrayWithArray:_halfArray];
        for(int i=0;i<indexHalfDayArray.count;i++) {
            NSDate *newDate = [indexHalfDayArray objectAtIndex:i];
            [daysSelectedArray addObject:newDate];
        }
        
        float value = indexHalfDayArray.count * 0.5;
        _generalCount = _generalCount + value;
        
        if (_generalCount < 0) {
            _generalCount = _generalCount *-1;
        }
        
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
        [_selectHolidayLabel setHidden:NO];
    }
    
    if (_completeArray.count > 0 || _halfArray.count > 0) {
        for(int i=0;i<daysSelectedArray.count;i++) {
            NSDate *date = daysSelectedArray[i];
            [_calendar selectDate:date scrollToDate:false];
        }
    }
    [_CalendarMainView setHidden:YES];
    _calendar.today = nil;
    [_calendar reloadData];
    
    if ([_checkHalfDayUser isEqualToString:@"0"]) {
        [_configButton setHidden:YES];
    }
    
    // Do any additional setup after loading the view from its nib.
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
    [_CalendarMainView setHidden:NO];
}

//DELEGADOS DE FUNCIONES DE ALENDARIO, COLORES, FECHAS MINIMAS Y MAXIMAS
- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar{
    return [self.dateFormatter1 dateFromString:_todayDayString];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar
{
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDate *someDate = [cal dateByAddingUnit:NSCalendarUnitMonth value:18 toDate:[NSDate date] options:0];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:someDate];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:someDate];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:someDate];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:someDate]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    NSDate *maxDate = [self.dateFormatter1 dateFromString:futureString];
    // El máximo es el menor entre 18 meses y la fecha límite del tipo de vacaciones (igual que Android).
    NSDate *limit = _maxLimitDate;
    // FSCalendar truena si hay fechas preseleccionadas fuera del rango: el límite nunca queda antes de ellas
    // (la validación del tipo avisa y no deja enviar fechas posteriores a su fecha límite).
    NSMutableArray *preselected = [NSMutableArray arrayWithArray:_completeArray ?: @[]];
    [preselected addObjectsFromArray:_halfArray ?: @[]];
    for (id date in preselected) {
        if (limit && [date isKindOfClass:[NSDate class]] && [date compare:limit] == NSOrderedDescending) limit = date;
    }
    if (limit && (!maxDate || [limit compare:maxDate] == NSOrderedAscending)) {
        return limit;
    }
    return maxDate;
}

- (void)calendar:(FSCalendar *)calendar boundingRectWillChange:(CGRect)bounds animated:(BOOL)animated {
    // Do other updates here
    [self.view layoutIfNeeded];
}
/*
- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillSelectionColorForDate:(NSDate *)date {
    
    if (daysSelectedArray.count > 0 ) {
        if ([indexHalfDayArray containsObject:date]) {
            return [UIColor whiteColor];
        } else {
            return [UIColor colorNamed:@"Text_blanco"];
        }
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }
}

- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillDefaultColorForDate:(NSDate *)date {
    if (daysSelectedArray.count > 0 ) {
        if ([indexHalfDayArray containsObject:date]) {
            return [UIColor whiteColor];
        } else if ([daysSelectedArray containsObject:date]) {
            return [UIColor colorNamed:@"Text_blanco"];
        } else {
            return nil;
        }
    } else {
        return nil;
    }
}

- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance titleSelectionColorForDate:(NSDate *)date {
    if ([indexHalfDayArray containsObject:date]) {
        return [UIColor colorNamed:@"Text_blanco"];
    } else {
        return [UIColor whiteColor];
    }
}
*/


- ( UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance titleDefaultColorForDate:(NSDate *)date {
    NSArray *todayArray = [_todayDayString componentsSeparatedByString:@"/"];
    NSString *todayDay = [NSString stringWithFormat:@"%@", todayArray[2]];
    NSString *todayMonth = [NSString stringWithFormat:@"%@", todayArray[1]];
    NSString *todayYear = [NSString stringWithFormat:@"%@", todayArray[0]];
    
    todayDay = [todayDay stringByReplacingOccurrencesOfString:@"/" withString:@""];
    todayMonth = [todayMonth stringByReplacingOccurrencesOfString:@"/" withString:@""];
    todayYear = [todayYear stringByReplacingOccurrencesOfString:@"/" withString:@""];
    
    NSString *totalToday = [NSString stringWithFormat:@"%@%@%@", todayYear, todayMonth, todayDay];
    int totalTodayNumber = [totalToday intValue];
    
    NSArray *preDate = [[NSString stringWithFormat:@"%@", date] componentsSeparatedByString:@" "];
    NSString *dateString = [NSString stringWithFormat:@"%@", preDate[0]];
    dateString = [dateString stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSArray *dateArray = [dateString componentsSeparatedByString:@"-"];
    
    NSString *dateDay = [NSString stringWithFormat:@"%@", dateArray[2]];
    NSString *dateMonth = [NSString stringWithFormat:@"%@", dateArray[1]];
    NSString *dateYear = [NSString stringWithFormat:@"%@", dateArray[0]];
    
    dateDay = [dateDay stringByReplacingOccurrencesOfString:@"-" withString:@""];
    dateMonth = [dateMonth stringByReplacingOccurrencesOfString:@"-" withString:@""];
    dateYear = [dateYear stringByReplacingOccurrencesOfString:@"-" withString:@""];
    
    NSString *totalDate = [NSString stringWithFormat:@"%@%@%@", dateYear, dateMonth, dateDay];
    int totalDateNumber = [totalDate intValue];
    
    if (totalDateNumber < totalTodayNumber) {
        return [UIColor grayColor];
    } else if ([indexHalfDayArray containsObject:date]) {
        return  [UIColor colorNamed:@"Text_blanco"]; //[UIColor whiteColor];
    } else {
        return   [UIColor colorNamed:@"Text_blanco"]; //[UIColor whiteColor];
    }
}

- (void)calendar:(FSCalendar *)calendar didSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    // Bloqueo: no se puede solicitar para hoy ni días pasados
    NSCalendar *gregorian = [NSCalendar currentCalendar];
    NSDate *startOfSelected = [gregorian dateFromComponents:[gregorian components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:date]];
    NSDate *startOfToday = [gregorian dateFromComponents:[gregorian components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:[NSDate date]]];
    if ([startOfSelected compare:startOfToday] != NSOrderedDescending) {
        [calendar deselectDate:date];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"No puedes seleccionar el día de hoy ni días anteriores." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }
    // Bloqueo: no permitir seleccionar más días que los disponibles (num_totalvacaciones - num_diasagendados)
    if (_availableDaysLimit > 0 && (_generalCount + 1) > _availableDaysLimit) {
        [calendar deselectDate:date];
        NSString *availStr = [[NSString stringWithFormat:@"%.1f", _availableDaysLimit] hasSuffix:@".5"]
            ? [NSString stringWithFormat:@"%.1f", _availableDaysLimit]
            : [NSString stringWithFormat:@"%.0f", _availableDaysLimit];
        NSString *msg = [NSString stringWithFormat:@"Solo cuentas con %@ días disponibles. No puedes seleccionar más.", availStr];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }
   // //NSLog(@"did select date %@",[self.dateFormatter1 stringFromDate:date]);
    _generalCount = _generalCount + 1;
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:date];
    formatter.locale = [NSLocale currentLocale];
    _selectDate = [NSString stringWithFormat:@"%@ de %@ del %@", day, monthName, year];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    //        _selectDateValue = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    //    }
    
    if (monthPosition == FSCalendarMonthPositionNext || monthPosition == FSCalendarMonthPositionPrevious) {
        [calendar setCurrentPage:date animated:YES];
    }
    BOOL isTheObjectThere = [daysSelectedArray containsObject:date];
    if (isTheObjectThere != YES) {
        [daysSelectedArray addObject:date];
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
        [_selectHolidayLabel setHidden:NO];
    }
}

- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance borderSelectionColorForDate:(NSDate *)date {
    return nil ;//[UIColor colorNamed:@"Text_blanco"];
}

- (void)calendar:(FSCalendar *)calendar didDeselectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
   // //NSLog(@"did deselect date %@",[self.dateFormatter1 stringFromDate:date]);
    if ([indexHalfDayArray containsObject:date]) {
        _generalCount = _generalCount - 0.5;
    } else {
        _generalCount = _generalCount - 1;
    }
    [indexHalfDayArray removeObject:date];
    
    [daysSelectedArray removeObject:date];
    if (_generalCount > 0) {
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    } else {
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    }
    [_calendar reloadData];
}

- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar {
    [self changeMonthName];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)configAction:(id)sender {
    if (_generalCount == 0) {
    } else {
        [self showConfigView];
    }
}


- (IBAction)cancelMainAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)okMainAction:(id)sender {
    float limitDays = [_mainNumberOfDays floatValue];
    if (_generalCount > limitDays) {
        // El summary ya no siempre trae des_mensaje: si viene vacío se arma el mensaje con el límite de días.
        NSString *limitStr = [[NSString stringWithFormat:@"%.1f", limitDays] hasSuffix:@".5"] ? [NSString stringWithFormat:@"%.1f", limitDays] : [NSString stringWithFormat:@"%.0f", limitDays];
        NSString *fallbackMsg = [NSString stringWithFormat:@"Solo cuentas con %@ días disponibles. No puedes seleccionar más días.", limitStr];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:[Utils messageOrDefault:_messageSend fallback:fallbackMsg] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    } else {
        if (daysSelectedArray.count > 0) {
            [self sendDates];
            NSMutableDictionary *sendDatesDict = [[NSMutableDictionary alloc] init];
            [sendDatesDict setObject:datesArray forKey:@"periodos"];
            [delegate selectedDates:sendDatesDict];
            [self dismissViewControllerAnimated:YES completion:nil];
        }
    }
}

- (IBAction)cancelConfigAction:(id)sender {
    [indexHalfPreDayArray removeAllObjects];
    [daysPreSelectedArray removeAllObjects];
    [self hideConfigView];
}

- (IBAction)okConfigAction:(id)sender {
    if (indexHalfPreDayArray.count > 0) {
        
        for(int i=0;i<indexHalfPreDayArray.count;i++) {
            NSDate *newDate = [indexHalfPreDayArray objectAtIndex:i];
            if (![indexHalfDayArray containsObject:newDate]) {
                [indexHalfDayArray addObject:newDate];
            }
        }
        
        for(int i=0;i<daysPreSelectedArray.count;i++) {
            NSDate *newDate = [daysPreSelectedArray objectAtIndex:i];
            if ([indexHalfDayArray containsObject:newDate] && ![indexHalfPreDayArray containsObject:newDate]) {
                [indexHalfDayArray removeObject:newDate];
            }
        }
        
        float halfDays = indexHalfDayArray.count * 0.5;
        
        _generalCount = daysSelectedArray.count - halfDays;
        if (_generalCount < 0) {
            _generalCount = _generalCount * -1;
        }
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
        [daysPreSelectedArray removeAllObjects];
        [indexHalfPreDayArray removeAllObjects];
    } else {
        for(int i=0;i<daysPreSelectedArray.count;i++) {
            NSDate *newDate = [daysPreSelectedArray objectAtIndex:i];
            if ([indexHalfDayArray containsObject:newDate]) {
                [indexHalfDayArray removeObject:newDate];
            }
        }
        
        _generalCount = daysSelectedArray.count;
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _selectHolidayLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    }
    [daysPreSelectedArray removeAllObjects];
    [_calendar reloadData];
    [self hideConfigView];
}

-(void)showConfigView {
    [UIView transitionWithView:self.view duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    animations:^ {
                        [_CalendarMainView setHidden:YES];
                        [_configDaysView setHidden:NO];
                        NSArray *sortedArray = [daysSelectedArray sortedArrayUsingComparator:^NSComparisonResult(NSString *obj1, NSString *obj2) {
                            return [obj1 compare: obj2];
                        }];
                        [daysSelectedArray removeAllObjects];
                        daysSelectedArray = [NSMutableArray arrayWithArray:sortedArray];
                        [_configDaysTableView reloadData];
                        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
                        if ([halfDaysString containsString:@".5"]) {
                            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
                        } else {
                            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
                        }
                        _textValue = _generalCount;
                        [self.view addSubview:_configDaysView];
                        [_configDaysTableView setUserInteractionEnabled:YES];
                        if (IS_IPHONE_5) {
                            _contentViewHeight.constant = 410;
                            [_configDaysView setFrame:CGRectMake(_CalendarMainView.frame.origin.x, _CalendarMainView.frame.origin.y, _CalendarMainView.frame.size.width, 494)];
                        } else {
                            [_configDaysView setFrame:CGRectMake(_CalendarMainView.frame.origin.x, _CalendarMainView.frame.origin.y, _CalendarMainView.frame.size.width, _configDaysView.frame.size.height)];
                        }
                        
                    }
                    completion:^(BOOL finished){
                        if (finished) {
                            
                        }
                        ////NSLog(@"Animations completed.");
                        // do something…
                    }];
}

-(void)hideConfigView {
    
    [UIView transitionWithView:self.view duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromRight
                    animations:^ {
                        [_configDaysView setHidden:YES];
//                        _contentViewHeight.constant = 494;
//                        [_configDaysView setFrame:CGRectMake(_CalendarMainView.frame.origin.x, _CalendarMainView.frame.origin.y, _CalendarMainView.frame.size.width, 494)];
//                        [self.view setNeedsDisplay];
                        [_CalendarMainView setHidden:NO];
                        [_configDaysTableView setUserInteractionEnabled:NO];
                    }
                    completion:^(BOOL finished){
                        if (finished) {
                        }
                        ////NSLog(@"Animations completed.");
                        // do something…
                    }];
}

#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return daysSelectedArray.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _configDaysTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"DaysSelectedTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    DaysSelectedTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell)
    {
        listCell = [[DaysSelectedTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    NSDate *selectDate = daysSelectedArray[position];
    if ((([indexHalfDayArray containsObject:selectDate] && ![daysPreSelectedArray containsObject:selectDate])|| ([indexHalfPreDayArray containsObject:selectDate] && ![daysPreSelectedArray containsObject:selectDate]))) {
        [listCell.swtichHalfDay setOn:YES];
        listCell.dayNumberLabel.backgroundColor = [UIColor colorNamed:@"Primary"];
        [listCell.dayNumberLabel setTextColor:[UIColor colorNamed:@"Text_blanco"]];
        [listCell.halfDayLabel setTextColor:[UIColor colorNamed:@"Text_blanco"]];
        [listCell.halfDayLabel setAlpha:1.0];
        [listCell.swtichHalfDay setThumbTintColor: [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1.0]];
        [listCell.swtichHalfDay setAlpha:1.0];
        [indexHalfPreDayArray addObject:selectDate];
    } else {
        [listCell.swtichHalfDay setOn:NO];
        listCell.dayNumberLabel.backgroundColor = [UIColor colorNamed:@"Text Soft"];
        [listCell.dayNumberLabel setTextColor: [UIColor colorNamed:@"Text_blanco"]];
        [listCell.halfDayLabel setTextColor:[UIColor colorWithRed:(195/255.f) green:(192/255.f) blue:(196/255.f) alpha:1]];
        [listCell.swtichHalfDay setThumbTintColor: [UIColor colorWithRed:(191/255.f) green:(188/255.f) blue:(188/255.f) alpha:0.5]];
        [listCell.halfDayLabel setAlpha:0.5];
        [listCell.swtichHalfDay setAlpha:0.5];
    }
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:selectDate];
    listCell.delegate = self;
    int valueCheck = [day intValue];
    if (valueCheck < 10) {
        day = [day stringByReplacingOccurrencesOfString:@"0" withString:@""];
    }
    listCell.dayNumberLabel.text = day;
    listCell.swtichHalfDay.tag = position;
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:selectDate];
    listCell.monthLabel.text = monthName;
    
    return listCell;
}

//FUNCIÓN DE SWITCH EN MEDIOS DIAS

-(void)switchDays:(NSString*)daysSwitch {
    NSArray *components = [daysSwitch componentsSeparatedByString:@";"];
    if ([components[0] isEqualToString:@"YES"]) {
        NSString *value = [NSString stringWithFormat:@"%@", components[1]];
        int indexValue = [value intValue];
        _textValue = _textValue - 0.5;
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _textValue];
        if ([halfDaysString containsString:@".5"]) {
            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.1f días", _textValue];
        } else {
            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.f días", _textValue];
        }
        
        [indexHalfPreDayArray addObject:[daysSelectedArray objectAtIndex:indexValue]];
        
        NSOrderedSet *orderedSet = [NSOrderedSet orderedSetWithArray:indexHalfPreDayArray];
        NSArray *arrayWithoutDuplicates = [orderedSet array];
        
        [indexHalfPreDayArray removeAllObjects];
        indexHalfPreDayArray = [[NSMutableArray alloc] initWithArray:arrayWithoutDuplicates];
        
        
//        [indexHalfDayArray addObject:[daysSelectedArray objectAtIndex:indexValue]];
    } else {
        NSString *value = [NSString stringWithFormat:@"%@", components[1]];
        int indexValue = [value intValue];
        _textValue = _textValue + 0.5;
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _textValue];
        if ([halfDaysString containsString:@".5"]) {
            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.1f días", _textValue];
        } else {
            _selectConfigDaysLabel.text = [NSString stringWithFormat:@"%.f días", _textValue];
        }
        NSDate *date = [daysSelectedArray objectAtIndex:indexValue];
        [daysPreSelectedArray addObject:[daysSelectedArray objectAtIndex:indexValue]];
        [indexHalfPreDayArray removeObject:date];
        
        NSOrderedSet *orderedSet = [NSOrderedSet orderedSetWithArray:daysPreSelectedArray];
        NSArray *arrayWithoutDuplicates = [orderedSet array];
        
        [daysPreSelectedArray removeAllObjects];
        daysPreSelectedArray = [[NSMutableArray alloc] initWithArray:arrayWithoutDuplicates];
        
//        [indexHalfDayArray removeObject:date];
    }
}

-(void)sendDates{
    if (indexHalfDayArray.count > 0) {
        for(int i=0;i<indexHalfDayArray.count;i++) {
            NSDate *newDate = [indexHalfDayArray objectAtIndex:i];
            if ([daysSelectedArray containsObject:newDate]) {
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                [formatter setDateFormat:@"yyyy"];
                NSString *year = [formatter stringFromDate:newDate];
                [formatter setDateFormat:@"dd"];
                NSString *day = [formatter stringFromDate:newDate];
                [formatter setDateFormat:@"MM"];
                NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:newDate]];
                NSNumber *dayValue = [NSNumber numberWithFloat:0.5];
                NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                [datesDict setObject:dayValue forKey:@"num_dias"];
                formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                [formatter setDateFormat:@"EEEE"];
                NSString *dayName = [formatter stringFromDate:newDate];
                NSString *dateInit = [NSString stringWithFormat:@"%@,%@%@%@", dayName, year, monthNumber,day];
                [datesDict setObject:dateInit forKey:@"fec_ini"];
                [datesDict setObject:dateInit forKey:@"fec_fin"];
                [datesArray addObject:datesDict];
            }
        }
        [delegate halfDays:indexHalfDayArray];
    }
    
    // SE ELIMINA MEDIOS DIAS DEL ARRAY COMPLETO
    if (daysSelectedArray.count > 0) {
        for(int i=0;i<indexHalfDayArray.count;i++) {
            NSDate *newDate = [indexHalfDayArray objectAtIndex:i];
            if ([daysSelectedArray containsObject:newDate]) {
                [daysSelectedArray removeObject:newDate];
            }
        }
        
        //Orden Array Fechas
        NSArray *sortedArray = [daysSelectedArray sortedArrayUsingComparator:^NSComparisonResult(NSString *obj1, NSString *obj2) {
            return [obj1 compare: obj2];
        }];
        ////NSLog(@"Array: %@",sortedArray);
        int preValue = 0;
        for(int i=0;i<sortedArray.count;i++) {
            NSDate *newDate = [sortedArray objectAtIndex:i];
            NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
            [formatter setDateFormat:@"yyyy"];
            NSString *year = [formatter stringFromDate:newDate];
            [formatter setDateFormat:@"dd"];
            NSString *day = [formatter stringFromDate:newDate];
            [formatter setDateFormat:@"MM"];
            NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:newDate]];
            NSString *dateInit = [NSString stringWithFormat:@"%@%@%@", year, monthNumber,day];
            int dateValue = [dateInit intValue];
            
            NSDate *postDate;
            if (i == sortedArray.count-1) {
                postDate = [sortedArray objectAtIndex:i];
            } else {
                postDate = [sortedArray objectAtIndex:i+1];
            }
            
            [formatter setDateFormat:@"yyyy"];
            NSString *postYear = [formatter stringFromDate:postDate];
            [formatter setDateFormat:@"dd"];
            NSString *postDay = [formatter stringFromDate:postDate];
            [formatter setDateFormat:@"MM"];
            NSString *postMonthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:postDate]];
            NSString *postDateInit = [NSString stringWithFormat:@"%@%@%@", postYear, postMonthNumber,postDay];
            int postDateValue = [postDateInit intValue];
            
            if ([postMonthNumber isEqualToString:monthNumber]) {
                dateValue = dateValue - postDateValue;
            } else {
                dateValue = dateValue+[self getValueMonth:monthNumber] - postDateValue;
            }
            
            dateValue = dateValue *-1;
            if (i == 0) {
                if (dateValue <= 1) {
                    [daysConsecutiveArray addObject:sortedArray[i]];
                } else {
                    [daysArray addObject:sortedArray[i]];
                }
                preValue = dateValue;
            } else {
                if ((dateValue <= 1) && (i != sortedArray.count -1)) {
                    [daysConsecutiveArray addObject:sortedArray[i]];
                } else {
                    if (preValue <= 1) {
                        [daysConsecutiveArray addObject:sortedArray[i]];
                    } else {
                        [daysArray addObject:sortedArray[i]];
                    }
                }
                preValue = dateValue;
            }
        }
   
        
        if (daysArray.count > 0) {
            for(int i=0;i<daysArray.count;i++) {
                NSDate *firstDay = daysArray[i];
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                [formatter setDateFormat:@"yyyy"];
                NSString *yearFirst = [formatter stringFromDate:firstDay];
                [formatter setDateFormat:@"dd"];
                NSString *dayFirst = [formatter stringFromDate:firstDay];
                [formatter setDateFormat:@"MM"];
                NSString *firstMonthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:firstDay]];
                    
                NSNumber *dayValue = [NSNumber numberWithInteger:1];
                NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                [datesDict setObject:dayValue forKey:@"num_dias"];
                formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                [formatter setDateFormat:@"EEEE"];
                NSString *dayName = [formatter stringFromDate:firstDay];
                NSString *dateInit = [NSString stringWithFormat:@"%@,%@%@%@", dayName, yearFirst, firstMonthNumber,dayFirst];
                [datesDict setObject:dateInit forKey:@"fec_ini"];
                [datesDict setObject:dateInit forKey:@"fec_fin"];
                [datesArray addObject:datesDict];
            }
        }

        if (daysConsecutiveArray.count > 0) {
            preValue = 0;
            int jumpsValue = 0;
            int valueCount = 0;
            for(int i=0;i<daysConsecutiveArray.count;i++) {
                NSDate *consecutiveDate = [daysConsecutiveArray objectAtIndex:i];
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                [formatter setDateFormat:@"yyyy"];
                NSString *yearConsecutive = [formatter stringFromDate:consecutiveDate];
                [formatter setDateFormat:@"dd"];
                NSString *dayConsecutive = [formatter stringFromDate:consecutiveDate];
                [formatter setDateFormat:@"MM"];
                NSString *monthNumberConsecutive = [NSString stringWithFormat:@"%@", [formatter stringFromDate:consecutiveDate]];
                NSString *dateValuesConsecutive = [NSString stringWithFormat:@"%@%@%@", yearConsecutive, monthNumberConsecutive, dayConsecutive];
                int consecutiveValues = [dateValuesConsecutive intValue];
                
                NSDate *postDateConsecutive ;
                if (i == daysConsecutiveArray.count-1) {
                    postDateConsecutive = [daysConsecutiveArray objectAtIndex:i];
                } else {
                    postDateConsecutive = [daysConsecutiveArray objectAtIndex:i+1];
                }
                
                [formatter setDateFormat:@"yyyy"];
                NSString *postYearConsecutive = [formatter stringFromDate:postDateConsecutive];
                [formatter setDateFormat:@"dd"];
                NSString *postDayConsecutive = [formatter stringFromDate:postDateConsecutive];
                [formatter setDateFormat:@"MM"];
                NSString *postMonthNumberConsecutive = [NSString stringWithFormat:@"%@", [formatter stringFromDate:postDateConsecutive]];
                NSString *postDateInitConsecutive = [NSString stringWithFormat:@"%@%@%@", postYearConsecutive, postMonthNumberConsecutive,postDayConsecutive];
                int postDateValueConsecutive = [postDateInitConsecutive intValue];
                
                
                if ([postMonthNumberConsecutive isEqualToString:monthNumberConsecutive]) {
                    consecutiveValues = consecutiveValues - postDateValueConsecutive;
                } else {
                    if (![yearConsecutive isEqualToString:postYearConsecutive]) {
                        consecutiveValues = consecutiveValues+[self getValueMonth:monthNumberConsecutive] - postDateValueConsecutive + 8800;
                    } else {
                       consecutiveValues = consecutiveValues+[self getValueMonth:monthNumberConsecutive] - postDateValueConsecutive;
                    }
                }
                
                consecutiveValues = consecutiveValues *-1;
                valueCount = valueCount +1;
                if (consecutiveValues > 1 ) {
                    NSDate *firstDay = daysConsecutiveArray[jumpsValue];
                    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                    [formatter setDateFormat:@"yyyy"];
                    NSString *yearFirst = [formatter stringFromDate:firstDay];
                    [formatter setDateFormat:@"dd"];
                    NSString *dayFirst = [formatter stringFromDate:firstDay];
                    [formatter setDateFormat:@"MM"];
                    NSString *firstMonthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:firstDay]];
                    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                    [formatter setDateFormat:@"EEEE"];
                    NSString *dayNameIni = [formatter stringFromDate:firstDay];
                    
                    
                    NSDate *lastDate = daysConsecutiveArray[i];
                    [formatter setDateFormat:@"yyyy"];
                    NSString *lastYear = [formatter stringFromDate:lastDate];
                    [formatter setDateFormat:@"dd"];
                    NSString *lastDay = [formatter stringFromDate:lastDate];
                    [formatter setDateFormat:@"MM"];
                    NSString *lastMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:lastDate]];
                    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                    [formatter setDateFormat:@"EEEE"];
                    NSString *dayNameFin = [formatter stringFromDate:lastDate];
                    
                    NSNumber *dayValue = [NSNumber numberWithInteger:valueCount];
                    NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                    [datesDict setObject:dayValue forKey:@"num_dias"];
                    NSString *dateInit = [NSString stringWithFormat:@"%@,%@%@%@", dayNameIni, yearFirst, firstMonthNumber,dayFirst];
                    NSString *dateFin = [NSString stringWithFormat:@"%@,%@%@%@", dayNameFin, lastYear, lastMonth,lastDay];
                    [datesDict setObject:dateInit forKey:@"fec_ini"];
                    [datesDict setObject:dateFin forKey:@"fec_fin"];
                    [datesArray addObject:datesDict];
                    
                    jumpsValue = i+1;
                    valueCount = 0;
                } else {
                    if (i == daysConsecutiveArray.count - 1) {
                        NSDate *firstDay;
                        if (preValue == 1) {
                            firstDay = daysConsecutiveArray[jumpsValue];
                        } else {
                            firstDay = daysConsecutiveArray[0];
                        }
                        
                        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                        [formatter setDateFormat:@"yyyy"];
                        NSString *yearFirst = [formatter stringFromDate:firstDay];
                        [formatter setDateFormat:@"dd"];
                        NSString *dayFirst = [formatter stringFromDate:firstDay];
                        [formatter setDateFormat:@"MM"];
                        NSString *firstMonthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:firstDay]];
                        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                        [formatter setDateFormat:@"EEEE"];
                        NSString *dayNameIni = [formatter stringFromDate:firstDay];
                        
                        NSDate *lastDate = daysConsecutiveArray[i];
                        [formatter setDateFormat:@"yyyy"];
                        NSString *lastYear = [formatter stringFromDate:lastDate];
                        [formatter setDateFormat:@"dd"];
                        NSString *lastDay = [formatter stringFromDate:lastDate];
                        [formatter setDateFormat:@"MM"];
                        NSString *lastMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:lastDate]];
                        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                        [formatter setDateFormat:@"EEEE"];
                        NSString *dayNameFin = [formatter stringFromDate:lastDate];
                        
                        NSNumber *dayValue = [NSNumber numberWithInteger:valueCount];
                        NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                        [datesDict setObject:dayValue forKey:@"num_dias"];
                        NSString *dateInit = [NSString stringWithFormat:@"%@,%@%@%@", dayNameIni, yearFirst, firstMonthNumber,dayFirst];
                        NSString *dateFin = [NSString stringWithFormat:@"%@,%@%@%@", dayNameFin, lastYear, lastMonth,lastDay];
                        [datesDict setObject:dateInit forKey:@"fec_ini"];
                        [datesDict setObject:dateFin forKey:@"fec_fin"];
                        [datesArray addObject:datesDict];
                    }
                    preValue = consecutiveValues;
                }
            }
        }
        [delegate completeDays:daysSelectedArray];
    }
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _calendar.calendarHeaderView.collectionView;
    NSArray *check = [collection visibleCells];
    for(int i=0;i<check.count;i++) {
        FSCalendarHeaderCell * cell = [check objectAtIndex:i];
        cell.titleLabel.text = [cell.titleLabel.text capitalizedString];
    }
}

-(int)getValueMonth:(NSString*)month {
    if ([month isEqualToString:@"01"] || [month isEqualToString:@"03"] || [month isEqualToString:@"05"] || [month isEqualToString:@"07"] || [month isEqualToString:@"08"] || [month isEqualToString:@"10"] || [month isEqualToString:@"12"]) {
        return 70;
    } else if ([month isEqualToString:@"04"] || [month isEqualToString:@"06"] || [month isEqualToString:@"09"] || [month isEqualToString:@"11"]) {
        return 71;
    } else {
        NSDate *now = [NSDate date];
        
        NSCalendar *cal = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
        [cal setTimeZone:[NSTimeZone systemTimeZone]];
        
        NSRange dayRange = [cal rangeOfUnit:NSCalendarUnitDay
                                           inUnit:NSCalendarUnitMonth
                                          forDate:now];
        
        NSInteger numberOfDaysInCurrentMonth = dayRange.length;
        
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        [formatter setDateFormat:@"dd"];
        NSString *day = [formatter stringFromDate:now];
        day = [NSString stringWithFormat:@"%ld", (long)numberOfDaysInCurrentMonth];
        [formatter setDateFormat:@"MM"];
        NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
        
        if ([monthNumber isEqualToString:@"29"]) {
            return 71;
        } else {
            return 72;
        }
    }
}

@end

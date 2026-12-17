//
//  ManagerWorkerCalendarViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerWorkerCalendarViewController.h"

#import <QuartzCore/QuartzCore.h>
#import "DaysSelectedTableViewCell.h"
#import "FSCalendarCollectionView.h"
#define CELL_LIST_ID @"DaysSelectCell"

@interface ManagerWorkerCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance> {
    NSMutableArray *daysSelectedArray;
    NSMutableArray *daysPreSelectedArray;
    NSMutableArray *indexHalfDayArray;
    NSMutableArray *indexHalfPreDayArray;
    NSMutableArray *daysArray;
    NSMutableArray *daysConsecutiveArray;
    NSMutableArray *datesArray;
    NSMutableArray *checksValues;
}
@property (weak, nonatomic) IBOutlet UIView *calendarMainView;
@property (weak, nonatomic) IBOutlet UILabel *messageTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *daysLabel;
@property (weak, nonatomic) IBOutlet UILabel *daysSelectedLabel;
@property (weak, nonatomic) IBOutlet FSCalendar *calendarView;
@property (weak, nonatomic) IBOutlet UIButton *configDaysButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UILabel *daysselectedTitleLabel;

@property (strong, nonatomic) IBOutlet UIView *configView;
@property (weak, nonatomic) IBOutlet UILabel *numberOfDaysSelected;
@property (weak, nonatomic) IBOutlet UITableView *numberOfDaysTableView;
@property (weak, nonatomic) IBOutlet UIButton *cancelConfigButton;
@property (weak, nonatomic) IBOutlet UIButton *okokConfigButton;
@property (strong, nonatomic) NSString *selectDate;
@property (strong, nonatomic) NSString *selectDateValue;
@property (strong, nonatomic) NSString *todayDayString;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *contentViewHeight;
@property (weak, nonatomic) IBOutlet UIView *contentViewDays;
@property (weak, nonatomic) IBOutlet UILabel *selectConfigTitleLabel;

@property (nonatomic, assign) float generalCount;
@property (nonatomic, assign) float originalCount;
@property (nonatomic) BOOL newDatesToSend;
@property (nonatomic) BOOL forceChek;
@property (nonatomic, assign) float textValue;
@property (weak, nonatomic) IBOutlet UILabel *fontMediumLabel;

@end

@implementation ManagerWorkerCalendarViewController
@synthesize delegate;

//CALENDARIO PARA MODIFICAR LOS DIAS PREVIAMENTE SOLICITADOS

- (void)viewDidLoad {
    [super viewDidLoad];
    _generalCount = 0;
    _originalCount = 0;
    _textValue = 0;
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendarView setLocale:locale];
    _messageTitleLabel.text = _instructionMessage;
    [_configDaysButton setTitle:_buttonName forState:UIControlStateNormal];
    [_daysSelectedLabel setHidden:NO];
    _daysSelectedLabel.text = @"0 días";
    if (IS_IPHONE_5) {
        UIFont *font = _selectConfigTitleLabel.font;
        _daysselectedTitleLabel.font = [font fontWithSize:18];
        _daysSelectedLabel.font = [font fontWithSize:18];
        _selectConfigTitleLabel.font = [font fontWithSize:18];
        _numberOfDaysSelected.font = [font fontWithSize:18];
    }
    
   
    //    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendarView.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _selectDate = [[NSString alloc] init];
    _selectDateValue = [[NSString alloc] init];
    _todayDayString = [[NSString alloc] init];
    daysSelectedArray = [[NSMutableArray alloc] init];
    indexHalfDayArray = [[NSMutableArray alloc] init];
    daysArray = [[NSMutableArray alloc] init];
    daysConsecutiveArray = [[NSMutableArray alloc] init];
    datesArray = [[NSMutableArray alloc] init];
    daysPreSelectedArray = [[NSMutableArray alloc] init];
    indexHalfPreDayArray = [[NSMutableArray alloc] init];
    checksValues = [[NSMutableArray alloc] init];
    // "Vacaciones por autorizar" muestra los días disponibles según la fórmula:
    // solicitud: num_totalvacaciones - num_diasagendados
    // edición:   num_totalvacaciones - num_diasagendados + díasDelPeriodoEditado
    // (el parent envía ese valor en availableDaysLimit; si no llega, caemos al string previo)
    if (_availableDaysLimit > 0) {
        NSString *pre = [NSString stringWithFormat:@"%.1f", _availableDaysLimit];
        if ([pre hasSuffix:@".5"]) {
            _daysLabel.text = [NSString stringWithFormat:@"%.1f días", _availableDaysLimit];
        } else {
            _daysLabel.text = [NSString stringWithFormat:@"%.0f días", _availableDaysLimit];
        }
    } else {
        _daysLabel.text = _numberOfDays;
    }
    _calendarView.dataSource = self;
    _calendarView.delegate = self;
    _calendarMainView.layer.cornerRadius = 5;
    _configView.layer.cornerRadius = 5;
    _okButton.layer.cornerRadius = _okButton.frame.size.height / 2.0;
    _okButton.clipsToBounds = YES;
    _cancelButton.layer.cornerRadius = _cancelButton.frame.size.height / 2.0;
    _cancelButton.clipsToBounds = YES;
    _cancelConfigButton.layer.cornerRadius = _cancelConfigButton.frame.size.height / 2.0;
    _cancelConfigButton.clipsToBounds = YES;
    _okokConfigButton.layer.cornerRadius = _okokConfigButton.frame.size.height / 2.0;
    _okokConfigButton.clipsToBounds = YES;
    [_numberOfDaysTableView setUserInteractionEnabled:YES];
    _numberOfDaysTableView.delegate = self;
    _numberOfDaysTableView.dataSource = self;
    _numberOfDaysTableView.tableFooterView = [[UIView alloc] init];
    UIFont *font = _daysLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _calendarView.appearance.headerTitleFont = [font fontWithSize:14];
    _calendarView.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendarView.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendarView.firstWeekday = 2;
    NSDate *now = [NSDate date];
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
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    _originalCount = [monthNumber intValue] *-1;
    _dateFormatter1.dateFormat = @"yyyy/MM/dd";
    _calendarView.today = nil;
    
    if (_fromEdit == YES) {
        if (_datesArrayfromEdit.count > 0) {
            
            NSOrderedSet *orderedSetDuplicates = [NSOrderedSet orderedSetWithArray:_datesArrayfromEdit];
            
            daysSelectedArray = [NSMutableArray arrayWithArray:orderedSetDuplicates.array];
            if (_halfDayDatesFromEdit != nil) {
                // Solo cuentan como medio día los días que el periodo trae como medio día.
                int halfDaysCount = 0;
                for (NSString *dateEdit in daysSelectedArray) {
                    if ([_halfDayDatesFromEdit containsObject:dateEdit]) halfDaysCount++;
                }
                _generalCount = daysSelectedArray.count - (halfDaysCount * 0.5);
            } else if (_halfDay == YES) {
                _generalCount = 0.5;
            } else {
                _generalCount  = daysSelectedArray.count;
            }
                        
            NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
            if ([halfDaysString containsString:@".5"]) {
                _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
            } else {
                _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
            }
            [_daysSelectedLabel setHidden:NO];
        }
        
    } else {
        [checksValues addObject:@"NO"];
    }
        
    
    if (_fromEdit == YES) {
        if (_datesArrayfromEdit.count > 0) {
            NSMutableArray *copyArray = [[NSMutableArray alloc] init];
            NSMutableArray *halfDaysFromEditArray = [[NSMutableArray alloc] init];
            for(int i=0;i<daysSelectedArray.count;i++) {
                NSString *stringDate = daysSelectedArray[i];
                stringDate = [stringDate stringByReplacingOccurrencesOfString:@"-" withString:@" "];
                NSArray *arrayStrings = [stringDate componentsSeparatedByString:@" "];
                NSString *dayEdit = arrayStrings[0];
                dayEdit = [dayEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
                NSString *monthEdit = arrayStrings[1];
                monthEdit = [monthEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
                NSString *yearEdit = arrayStrings[2];
                yearEdit = [yearEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
                NSString *completeDate = [NSString stringWithFormat:@"%@/%@/%@", yearEdit, monthEdit, dayEdit];
                NSString *copyFullString = [NSString stringWithFormat:@"%@-%@-%@", yearEdit, monthEdit, dayEdit];
                NSDateFormatter *formatterCopy = [[NSDateFormatter alloc] init];
                formatterCopy.dateFormat = @"yyyy-MM-dd";
                NSDate *dateconverted = [formatterCopy dateFromString:copyFullString];
                [copyArray addObject:dateconverted];
                if ([_halfDayDatesFromEdit containsObject:daysSelectedArray[i]]) {
                    [halfDaysFromEditArray addObject:dateconverted];
                }
                NSDate *date = [_dateFormatter1 dateFromString:completeDate];
                [_calendarView selectDate:date scrollToDate:false];
            }
            [daysSelectedArray removeAllObjects];
            if (_halfDayDatesFromEdit != nil) {
                // Reagendar: se respetan los medios días reales del periodo.
                indexHalfDayArray = halfDaysFromEditArray;
            } else if (_halfDay == YES) {
                NSArray *indexNewArray = [NSArray arrayWithArray:copyArray];
                indexHalfDayArray = [NSMutableArray arrayWithArray:indexNewArray];
            }
            daysSelectedArray = copyArray;
        }
    } else {
        [_calendarView setCurrentPage:now];
    }
    [_calendarMainView setHidden:YES];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
    [_calendarMainView setHidden:NO];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)configDaysAction:(id)sender {
    if (daysSelectedArray.count > 0) {
        [self showConfigView];
    }
}

- (IBAction)cancelMainAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)okMainAction:(id)sender {
    int limitDays = 0;
    if (_fromEdit == YES) {
        limitDays = [_numberOfDays floatValue] + _datesArrayfromEdit.count;
    } else {
        limitDays = [_numberOfDays floatValue];
    }
    if (_generalCount > limitDays) {
        // El summary ya no siempre trae des_mensaje: si viene vacío se arma el mensaje con el límite de días.
        NSString *fallbackMsg = [NSString stringWithFormat:@"Solo hay %d días disponibles. No puedes seleccionar más días.", limitDays];
        [self showNewAlertWithTitle:@"Atención" andMessage:[Utils messageOrDefault:_messageSend fallback:fallbackMsg] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
    } else {
        if (daysSelectedArray.count > 0) {
            [self sendDates];
            if (![checksValues containsObject:@"NO"]) {
                [self checks];
            }
            NSMutableDictionary *sendDatesDict = [[NSMutableDictionary alloc] init];
            [sendDatesDict setObject:datesArray forKey:@"periodos"];
            [delegate selectedDates:sendDatesDict];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else {
            
        }
    }
}

-(void)checks {
    for(int i=0;i<datesArray.count;i++) {
        NSString *dateString = [NSString stringWithFormat:@"%@", [datesArray[i] objectForKey:@"fec_ini"]];
        for(int k=0;k<daysSelectedArray.count;k++) {
            int valueIndex = i;
            
            if (i == 0) {
                NSString *selectFirst = [NSString stringWithFormat:@"%@", daysSelectedArray[k]];
                NSArray *datesCheck = [selectFirst componentsSeparatedByString:@" "];
                NSArray *datesComponentsIniComp = [datesCheck[0] componentsSeparatedByString:@"-"];
                NSString *yearIni = [Utils cleanCharacters:datesComponentsIniComp[0]];
                NSString *monthIni = [Utils cleanCharacters:datesComponentsIniComp[1]];
                NSString *dayIni = [Utils cleanCharacters:datesComponentsIniComp[2]];
                NSString *complete = [NSString stringWithFormat:@"%@%@%@", yearIni, monthIni, dayIni];
                if ([dateString isEqualToString:complete]) {
                    [[datesArray objectAtIndex:valueIndex] setValue:_iduFolio forKey:@"idu_folio"];
                }
            }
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
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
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
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    }
    [daysPreSelectedArray removeAllObjects];
    [_calendarView reloadData];
    [self hideConfigView];
}
//DELGADOS DE CALENDARIO

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    // No se permite solicitar vacaciones para hoy ni días pasados → mínimo = mañana
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDate *tomorrow = [cal dateByAddingUnit:NSCalendarUnitDay value:1 toDate:[NSDate date] options:0];
    NSDateComponents *comps = [cal components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:tomorrow];
    return [cal dateFromComponents:comps];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar {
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
    // FSCalendar truena si hay fechas preseleccionadas fuera del rango: al reagendar, el límite nunca queda
    // antes de las fechas del periodo original (la API valida y responde 409 si pasan de la fecha límite).
    for (id raw in _datesArrayfromEdit ?: @[]) {
        NSDate *date = [raw isKindOfClass:[NSString class]] ? [WorkerHolidayWS dateFromPeriodString:raw] : nil;
        if (limit && date && [date compare:limit] == NSOrderedDescending) limit = date;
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

// Selección y colores por defecto se delegan a FSCalendar (azul del sistema) para que la solicitud
// del gerente luzca igual que la del colaborador. Antes esto devolvía "Dia_seleccionado" (blanco).
/*
- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];

    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];

    if (daysSelectedArray.count > 0 ) {
        if ([indexHalfDayArray containsObject:date]) {
            return [UIColor colorNamed:@"Text_blanco_Inverted"];
        } else if ([daysSelectedArray containsObject:date]) {
            return [UIColor colorNamed:@"Text_blanco"];
        } else {
            return nil;
        }
    } else {
        return nil;
    }
}

- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillSelectionColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];

    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    if (_fromEdit == YES) {
        if (daysSelectedArray.count > 0 ) {
            if ([indexHalfDayArray containsObject:date]) {
                return [UIColor colorNamed:@"Dia_seleccionado"];
            } else {
                return [UIColor colorNamed:@"Dia_seleccionado"];
            }
        } else {
            return [UIColor colorNamed:@"Dia_seleccionado"];
        }
    } else if (daysSelectedArray.count > 0 ) {
        if ([indexHalfDayArray containsObject:date]) {
            return [UIColor colorNamed:@"Dia_seleccionado"];
        } else {
            return [UIColor colorNamed:@"Dia_seleccionado"];
        }
    } else {
        return [UIColor colorNamed:@"Dia_seleccionado"];
    }
}

- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance titleSelectionColorForDate:(NSDate *)date {
    if ([indexHalfDayArray containsObject:date]) {
        return [UIColor colorNamed:@"Text_blanco"];
    } else {
        return [UIColor colorNamed:@"Text_blanco_Inverted"];
    }
}
*/

- ( UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance titleDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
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
    } else if (daysSelectedArray.count > 0) {
        if ([indexHalfDayArray containsObject:date]) {
            return [UIColor colorNamed:@"Text_blanco"];
        } else {
            return [UIColor colorNamed:@"Text_blanco"];
        }
    } else {
        if (_fromEdit == YES) {
            if ([daysSelectedArray containsObject:futureString]) {
                return [UIColor colorNamed:@"Text_blanco_Inverted"];
            } else {
                return [UIColor colorNamed:@"Text_blanco"];
            }
        } else {
            return [UIColor colorNamed:@"Text_blanco"];
        }
        return [UIColor colorNamed:@"Text_blanco"];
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
    // Bloqueo: no permitir seleccionar más días que los disponibles del colaborador
    if (_availableDaysLimit > 0 && (_generalCount + 1) > _availableDaysLimit) {
        [calendar deselectDate:date];
        NSString *availStr = [[NSString stringWithFormat:@"%.1f", _availableDaysLimit] hasSuffix:@".5"]
            ? [NSString stringWithFormat:@"%.1f", _availableDaysLimit]
            : [NSString stringWithFormat:@"%.0f", _availableDaysLimit];
        NSString *msg = _exceedDaysMessage.length > 0 ? _exceedDaysMessage
            : [NSString stringWithFormat:@"El colaborador solo cuenta con %@ días disponibles. No puedes seleccionar más.", availStr];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }
    ////NSLog(@"did select date %@",[self.dateFormatter1 stringFromDate:date]);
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
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
        [_daysSelectedLabel setHidden:NO];
    }
}

- (nullable UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance borderSelectionColorForDate:(NSDate *)date {
    return nil;
}

- (void)calendar:(FSCalendar *)calendar didDeselectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    ////NSLog(@"did deselect date %@",[self.dateFormatter1 stringFromDate:date]);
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
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    } else {
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
        if ([halfDaysString containsString:@".5"]) {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
        } else {
            _daysSelectedLabel.text = [NSString stringWithFormat:@"%.f días", _generalCount];
        }
    }
    [_calendarView reloadData];
}

- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar {
    [self changeMonthName];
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
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _numberOfDaysTableView.frame.size.width, 1.0)];
    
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
    if(!listCell){
        listCell = [[DaysSelectedTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
//    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
//    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
//    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
//    NSString *stringDate = daysSelectedArray[position];
//    stringDate = [stringDate stringByReplacingOccurrencesOfString:@"-" withString:@" "];
//    NSArray *arrayStrings = [stringDate componentsSeparatedByString:@" "];
//    NSString *dayEdit = arrayStrings[0];
//    dayEdit = [dayEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
//    NSString *monthEdit = arrayStrings[1];
//    monthEdit = [monthEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
//    NSString *yearEdit = arrayStrings[2];
//    yearEdit = [yearEdit stringByReplacingOccurrencesOfString:@" " withString:@""];
//    NSString *completeDate = [NSString stringWithFormat:@"%@/%@/%@", yearEdit, monthEdit, dayEdit];
//    NSDate *selectDate = [_dateFormatter1 dateFromString:completeDate];
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    NSDate *selectDate = daysSelectedArray[position];
    if ((([indexHalfDayArray containsObject:selectDate] && ![daysPreSelectedArray containsObject:selectDate])|| ([indexHalfPreDayArray containsObject:selectDate] && ![daysPreSelectedArray containsObject:selectDate]))) {
        [listCell.swtichHalfDay setOn:YES];
        listCell.dayNumberLabel.backgroundColor = [UIColor colorNamed:@"Primary"];
        [listCell.dayNumberLabel setTextColor:[UIColor whiteColor]];
        [listCell.halfDayLabel setTextColor:[UIColor colorNamed:@"Text_blanco"]];
        [listCell.halfDayLabel setAlpha:1.0];
        [listCell.swtichHalfDay setThumbTintColor: [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1.0]];
        [listCell.swtichHalfDay setAlpha:1.0];
        [indexHalfPreDayArray addObject:selectDate];
    } else {
        [listCell.swtichHalfDay setOn:NO];
        listCell.dayNumberLabel.backgroundColor = [UIColor colorNamed:@"Text Soft"];
        [listCell.dayNumberLabel setTextColor: [UIColor whiteColor]];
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

-(void)showConfigView {
    [UIView transitionWithView:self.view duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    animations:^ {
                        [_calendarMainView setHidden:YES];
                        [_configView setHidden:NO];
                        [_numberOfDaysTableView reloadData];_numberOfDaysSelected.text = [NSString stringWithFormat:@"%lu días", (unsigned long)daysSelectedArray.count];
                        [self.view addSubview:_configView];
                        NSArray *sortedArray = [daysSelectedArray sortedArrayUsingComparator:^NSComparisonResult(NSString *obj1, NSString *obj2) {
                            return [obj1 compare: obj2];
                        }];
                        [daysSelectedArray removeAllObjects];
                        daysSelectedArray = [NSMutableArray arrayWithArray:sortedArray];
                        [_numberOfDaysTableView reloadData];
                        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _generalCount];
                        if ([halfDaysString containsString:@".5"]) {
                            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.1f días", _generalCount];
                        } else {
                            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.f días", _generalCount];
                        }
                        _textValue = _generalCount;
                        [_numberOfDaysTableView setUserInteractionEnabled:YES];
                        if (IS_IPHONE_5) {
                            _contentViewHeight.constant = 410;
                            [_configView setFrame:CGRectMake(_calendarMainView.frame.origin.x, _calendarMainView.frame.origin.y, _calendarMainView.frame.size.width, 494)];
                        } else {
                             [_configView setFrame:CGRectMake(_calendarMainView.frame.origin.x, _calendarMainView.frame.origin.y, _calendarMainView.frame.size.width, _configView.frame.size.height)];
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
                        [_configView setHidden:YES];
                        //                        _contentViewHeight.constant = 494;
                        //                        [_configDaysView setFrame:CGRectMake(_CalendarMainView.frame.origin.x, _CalendarMainView.frame.origin.y, _CalendarMainView.frame.size.width, 494)];
                        //                        [self.view setNeedsDisplay];
                        [_calendarMainView setHidden:NO];
                        [_numberOfDaysTableView setUserInteractionEnabled:NO];
                    }
                    completion:^(BOOL finished){
                        if (finished) {
                            
                        }
                        ////NSLog(@"Animations completed.");
                        // do something…
                    }];
}

-(void)switchDays:(NSString*)daysSwitch {
    NSArray *components = [daysSwitch componentsSeparatedByString:@";"];
    if ([components[0] isEqualToString:@"YES"]) {
        NSString *value = [NSString stringWithFormat:@"%@", components[1]];
        int indexValue = [value intValue];
        _textValue = _textValue - 0.5;
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _textValue];
        if ([halfDaysString containsString:@".5"]) {
            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.1f días", _textValue];
        } else {
            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.f días", _textValue];
        }
        [indexHalfPreDayArray addObject:[daysSelectedArray objectAtIndex:indexValue]];
        
        
        NSOrderedSet *orderedSet = [NSOrderedSet orderedSetWithArray:indexHalfPreDayArray];
        NSArray *arrayWithoutDuplicates = [orderedSet array];
               
        [indexHalfPreDayArray removeAllObjects];
        indexHalfPreDayArray = [[NSMutableArray alloc] initWithArray:arrayWithoutDuplicates];
        
    } else {
        NSString *value = [NSString stringWithFormat:@"%@", components[1]];
        int indexValue = [value intValue];
        _textValue = _textValue + 0.5;
        NSString *halfDaysString = [NSString stringWithFormat:@"%f", _textValue];
        if ([halfDaysString containsString:@".5"]) {
            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.1f días", _textValue];
        } else {
            _numberOfDaysSelected.text = [NSString stringWithFormat:@"%.f días", _textValue];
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

-(void)sendDates {
    //Orden Array Fechas
    NSArray *firstOrder = [daysSelectedArray sortedArrayUsingComparator:^NSComparisonResult(NSString *obj1, NSString *obj2) {
        return [obj1 compare: obj2];
    }];
    
    [daysSelectedArray removeAllObjects];
    [daysSelectedArray addObjectsFromArray:firstOrder];
    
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
                NSString *dateInit = [NSString stringWithFormat:@"%@%@%@", year, monthNumber,day];
                NSString *dateString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber,year];
                [datesDict setObject:dateInit forKey:@"fec_ini"];
                [datesDict setObject:dateInit forKey:@"fec_fin"];
                if (_fromEdit == YES) {
                    if (daysSelectedArray.count == 1) {
                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                        [checksValues addObject:@"NO"];
                    } else if ([_datesArrayfromEdit containsObject:dateString]) {
                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                        [checksValues addObject:@"NO"];
                    } else {
                        _newDatesToSend = YES;
                        [checksValues addObject:@"YES"];
                        [datesDict setObject:@"0" forKey:@"idu_folio"];
                    }
                }
                [datesArray addObject:datesDict];
            }
        }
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
                NSString *dateInit = [NSString stringWithFormat:@"%@%@%@", yearFirst, firstMonthNumber,dayFirst];
                NSString *dateString = [NSString stringWithFormat:@"%@-%@-%@", dayFirst, firstMonthNumber,yearFirst];
                [datesDict setObject:dateInit forKey:@"fec_ini"];
                [datesDict setObject:dateInit forKey:@"fec_fin"];
                
                NSDate *dateCheckNew = daysSelectedArray[0];
                [formatter setDateFormat:@"yyyy"];
                NSString *yearFirstCheck = [formatter stringFromDate:dateCheckNew];
                [formatter setDateFormat:@"dd"];
                NSString *dayFirstCheck = [formatter stringFromDate:dateCheckNew];
                [formatter setDateFormat:@"MM"];
                NSString *firstMonthNumberCheck = [NSString stringWithFormat:@"%@", [formatter stringFromDate:dateCheckNew]];
                
                NSString *checkAllDates = [NSString stringWithFormat:@"%@-%@-%@", dayFirstCheck, firstMonthNumberCheck, yearFirstCheck];
                if (_fromEdit == YES) {
                    if (daysSelectedArray.count == 1) {
                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                        _newDatesToSend = NO;
                        [checksValues addObject:@"NO"];
                    } else if ([_datesArrayfromEdit containsObject:dateString] && [daysSelectedArray containsObject:dateString] ) {
                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                        [checksValues addObject:@"NO"];
                        _newDatesToSend = NO;
                    } else {
                        [datesDict setObject:@"0" forKey:@"idu_folio"];
                        [checksValues addObject:@"YES"];
                        _newDatesToSend = YES;
                    }
                }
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
                    
                    
                    NSDate *lastDate = daysConsecutiveArray[i];
                    [formatter setDateFormat:@"yyyy"];
                    NSString *lastYear = [formatter stringFromDate:lastDate];
                    [formatter setDateFormat:@"dd"];
                    NSString *lastDay = [formatter stringFromDate:lastDate];
                    [formatter setDateFormat:@"MM"];
                    NSString *lastMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:lastDate]];
                    
                    
                    NSNumber *dayValue = [NSNumber numberWithInteger:valueCount];
                    NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                    [datesDict setObject:dayValue forKey:@"num_dias"];
                    NSString *dateInit = [NSString stringWithFormat:@"%@%@%@", yearFirst, firstMonthNumber,dayFirst];
                    NSString *dateSring = [NSString stringWithFormat:@"%@%@%@", dayFirst, firstMonthNumber,yearFirst];
                    NSString *dateFin = [NSString stringWithFormat:@"%@%@%@", lastYear, lastMonth,lastDay];
                
                    jumpsValue = i+1;
                    valueCount = 0;
                    
                    BOOL checkDatesValid = NO;
                    if (_fromEdit == YES) {
                        if (indexHalfDayArray.count == 0) {
                            if (daysArray.count == 0) {
                                if (datesArray.count > 0) {
                                    NSString *folioString = [NSString stringWithFormat:@"%@", [datesArray[0] objectForKey:@"idu_folio"]];
                                    
                                    if ([folioString intValue] != 0) {
                                        [datesDict setObject:@"0" forKey:@"idu_folio"];
                                    } else {
                                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                    }
                                } else {
                                    [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                }
                                checkDatesValid = YES;
                                _newDatesToSend = NO;
                                [checksValues addObject:@"NO"];
                            }
                        }
                        NSString *stringToDate;
                        for(int m=0;m<daysConsecutiveArray.count;m++) {
                            NSDate *checkDate = daysConsecutiveArray[m];
                            [formatter setDateFormat:@"yyyy"];
                            NSString *checkYear = [formatter stringFromDate:checkDate];
                            [formatter setDateFormat:@"dd"];
                            NSString *checkDay = [formatter stringFromDate:checkDate];
                            [formatter setDateFormat:@"MM"];
                            NSString *checkMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:checkDate]];
                            stringToDate = [NSString stringWithFormat:@"%@-%@-%@", checkDay, checkMonth, checkYear];
                            NSDate *dateCheckNew = daysSelectedArray[0];
                             [formatter setDateFormat:@"yyyy"];
                             NSString *yearFirstCheck = [formatter stringFromDate:dateCheckNew];
                             [formatter setDateFormat:@"dd"];
                             NSString *dayFirstCheck = [formatter stringFromDate:dateCheckNew];
                             [formatter setDateFormat:@"MM"];
                             NSString *firstMonthNumberCheck = [NSString stringWithFormat:@"%@", [formatter stringFromDate:dateCheckNew]];
                             
                             NSString *checkAllDates = [NSString stringWithFormat:@"%@-%@-%@", dayFirstCheck, firstMonthNumberCheck, yearFirstCheck];
                            if ([_datesArrayfromEdit containsObject:stringToDate] && (jumpsValue == 1)) {
//                                [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                if (datesArray.count > 0) {
                                    NSString *folioString = [NSString stringWithFormat:@"%@", [datesArray[0] objectForKey:@"idu_folio"]];
                                    
                                    if ([folioString intValue] != 0) {
                                        [datesDict setObject:@"0" forKey:@"idu_folio"];
                                    } else {
                                        [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                    }
                                } else {
                                    [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                }
                                checkDatesValid = YES;
                                _newDatesToSend = NO;
                                [checksValues addObject:@"NO"];
                            } else {
                                if (m == daysConsecutiveArray.count-1) {
                                    if (checkDatesValid != YES) {
                                         [datesDict setObject:@"0" forKey:@"idu_folio"];
                                        _newDatesToSend = YES;
                                        [checksValues addObject:@"YES"];
                                    }
                                }
                            }
                        }
                    }
                    [datesDict setObject:dateInit forKey:@"fec_ini"];
                    [datesDict setObject:dateFin forKey:@"fec_fin"];
                    
                    [datesArray addObject:datesDict];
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
                        
                        
                        NSDate *lastDate = daysConsecutiveArray[i];
                        [formatter setDateFormat:@"yyyy"];
                        NSString *lastYear = [formatter stringFromDate:lastDate];
                        [formatter setDateFormat:@"dd"];
                        NSString *lastDay = [formatter stringFromDate:lastDate];
                        [formatter setDateFormat:@"MM"];
                        NSString *lastMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:lastDate]];
                        
                        NSNumber *dayValue = [NSNumber numberWithInteger:valueCount];
                        NSMutableDictionary *datesDict = [[NSMutableDictionary alloc] init];
                        [datesDict setObject:dayValue forKey:@"num_dias"];
                        NSString *dateInit = [NSString stringWithFormat:@"%@%@%@", yearFirst, firstMonthNumber,dayFirst];
                        NSString *dateFin = [NSString stringWithFormat:@"%@%@%@", lastYear, lastMonth,lastDay];
                        [datesDict setObject:dateInit forKey:@"fec_ini"];
                        [datesDict setObject:dateFin forKey:@"fec_fin"];
                        BOOL checkDatesValid = NO;
                        if (_fromEdit == YES) {
                            if (indexHalfDayArray.count == 0) {
                                if (daysArray.count == 0) {
                                    [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                    checkDatesValid = YES;
                                    _newDatesToSend = NO;
                                    [checksValues addObject:@"NO"];
                                }
                            }
                            NSString *stringToDate;
                            for(int m=0;m<daysConsecutiveArray.count;m++) {
                                NSDate *checkDate = daysConsecutiveArray[m];
                                [formatter setDateFormat:@"yyyy"];
                                NSString *checkYear = [formatter stringFromDate:checkDate];
                                [formatter setDateFormat:@"dd"];
                                NSString *checkDay = [formatter stringFromDate:checkDate];
                                [formatter setDateFormat:@"MM"];
                                NSString *checkMonth = [NSString stringWithFormat:@"%@", [formatter stringFromDate:checkDate]];
                                stringToDate = [NSString stringWithFormat:@"%@-%@-%@", checkDay, checkMonth, checkYear];
                                NSDate *dateCheckNew = daysSelectedArray[0];
                                [formatter setDateFormat:@"yyyy"];
                                NSString *yearFirstCheck = [formatter stringFromDate:dateCheckNew];
                                [formatter setDateFormat:@"dd"];
                                NSString *dayFirstCheck = [formatter stringFromDate:dateCheckNew];
                                [formatter setDateFormat:@"MM"];
                                NSString *firstMonthNumberCheck = [NSString stringWithFormat:@"%@", [formatter stringFromDate:dateCheckNew]];
                                
                                NSString *checkAllDates = [NSString stringWithFormat:@"%@-%@-%@", dayFirstCheck, firstMonthNumberCheck, yearFirstCheck];
                                if ([_datesArrayfromEdit containsObject:stringToDate]) {
                                    if (datesArray.count > 0) {
                                        NSString *folioString = [NSString stringWithFormat:@"%@", [datesArray[0] objectForKey:@"idu_folio"]];
                                        
                                        if ([folioString intValue] != 0) {
                                            [datesDict setObject:@"0" forKey:@"idu_folio"];
                                        } else {
                                            [datesDict setObject:_iduFolio forKey:@"idu_folio"];
                                        }
                                    }
                                    checkDatesValid = YES;
                                    _newDatesToSend = NO;
                                    [checksValues addObject:@"NO"];
                                } else {
                                    if (m == daysConsecutiveArray.count-1) {
                                        if (checkDatesValid != YES) {
                                             [datesDict setObject:@"0" forKey:@"idu_folio"];
                                            _newDatesToSend = YES;
                                            [checksValues addObject:@"YES"];
                                        }
                                    }
                                }
                            }
                        }
                        [datesArray addObject:datesDict];
                    }
                    preValue = consecutiveValues;
                }
            }
        }
    }
}

#pragma mark - Show new Alert
-(void) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel{
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    [alert setAcceptBlock:accept];
    [alert setCancelBlock:cancel];
    [alert restartView];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert imageHidden];
//    [alert titleHidden];
    if(!btnCancel)
        [alert buttonCancelHidden];
    alert.lblTitle.text = title;
    alert.lblMessage.text = message;
    [alert.btnAccept setTitle:titleBtn forState:UIControlStateNormal];
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _calendarView.calendarHeaderView.collectionView;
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

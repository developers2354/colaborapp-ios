//
//  CalenderModalViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/6/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "CalenderModalViewController.h"

#import "FSCalendarCollectionView.h"

@interface CalenderModalViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance>

@property (weak, nonatomic) IBOutlet UILabel *startLabel;
@property (weak, nonatomic) IBOutlet UILabel *yearLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;

@property (weak, nonatomic) IBOutlet UIView *calendarView;

@property (weak, nonatomic) IBOutlet FSCalendar *calendar;

@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (strong, nonatomic) NSString *selectDate;
@property (strong, nonatomic) NSString *selectDateValue;
@property (strong, nonatomic) NSString *todayDayString;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (weak, nonatomic) IBOutlet UIView *calendarMainView;
@property (weak, nonatomic) IBOutlet UILabel *fontMediumLabel;

@end

@implementation CalenderModalViewController
@synthesize delegate;

//CLASE DE CALENDARIO PARA EL MODULO DE CARTAS LABORALES - GUARDERIA

- (void)viewDidLoad {
    [super viewDidLoad];
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendar setLocale:locale];
//    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    UIFont *font = _dateLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _calendar.appearance.headerTitleFont = [font fontWithSize:14];
    _calendar.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendar.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendar.appearance.selectionColor = Colors.coppelBlueWashed;
    _calendar.firstWeekday = 2;
    _selectDate = [[NSString alloc] init];
    _selectDateValue = [[NSString alloc] init];
    _todayDayString = [[NSString alloc] init];
    _calendar.dataSource = self;
    _calendar.delegate = self;
    _calendarMainView.layer.cornerRadius = 3;
    _okButton.layer.cornerRadius = 5;
    _cancelButton.layer.cornerRadius = 5;
    NSDate *now = [NSDate date];
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:now];
    _yearLabel.text = year;
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:now];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:now];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    if ([idInOut isEqualToString:@"0"]) {
        _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    } else {
        _todayDayString = _inOutDay;
        _startLabel.text = @"Fin de vacaciones";
    }
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"LLL"];
    NSString *monthName = [formatter stringFromDate:now];
    monthName = [monthName capitalizedString];
    _dateLabel.text = [NSString stringWithFormat:@"%@, %@ %@", dayName, monthName, day];
    if (IS_IPHONE_5) {
        UIFont *font = _dateLabel.font;
        _dateLabel.font = [font fontWithSize:26];
    }
    _dateFormatter1.dateFormat = @"yyyy/MM/dd";
    _calendar.today = nil;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


- (void)viewDidAppear:(BOOL)animated {
    [self changeMonthName];
}

//ACCIONES DE BOTONES

- (IBAction)okAction:(id)sender {
    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    if ([idInOut isEqualToString:@"0"]) {
        [delegate getDays:_selectDate initialDate:_selectDateValue idDay:_idDay];
    } else {
        [delegate getDays:_selectDate idDay:_idDay];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}


- (IBAction)closeAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar
{
    return [self.dateFormatter1 dateFromString:_todayDayString];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar
{
    return [self.dateFormatter1 dateFromString:@"2030/05/31"];
}

- (void)calendar:(FSCalendar *)calendar boundingRectWillChange:(CGRect)bounds animated:(BOOL)animated
{
    // Do other updates here
    [self.view layoutIfNeeded];
}

- (void)calendar:(FSCalendar *)calendar didSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    //NSLog(@"did select date %@",[self.dateFormatter1 stringFromDate:date]);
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
    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    if ([idInOut isEqualToString:@"0"]) {
        _selectDateValue = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    }
    
    if (monthPosition == FSCalendarMonthPositionNext || monthPosition == FSCalendarMonthPositionPrevious) {
        [calendar setCurrentPage:date animated:YES];
    }
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:date];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"LLL"];
    NSString *monthNameShow = [formatter stringFromDate:date];
    monthNameShow = [monthNameShow capitalizedString];
    _yearLabel.text = year;
    _dateLabel.text = [NSString stringWithFormat:@"%@, %@ %@", dayName, monthNameShow, day];
}

- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:calendar.currentPage];
    _yearLabel.text = year;
    [self changeMonthName];
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _calendar.calendarHeaderView.collectionView;
    NSArray *check = [collection visibleCells];
    for(int i=0;i<check.count;i++) {
        FSCalendarHeaderCell * cell = [check objectAtIndex:i];
        cell.titleLabel.text = [cell.titleLabel.text capitalizedString];
    }
}

@end

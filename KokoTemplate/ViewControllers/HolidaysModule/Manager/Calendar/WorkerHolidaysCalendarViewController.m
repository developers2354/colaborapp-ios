//
//  WorkerHolidaysCalendarViewController.m
//  KokoTemplate
//
//  Created by SNAKE on 7/30/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkerHolidaysCalendarViewController.h"
#import "ManagerHolidaysWS.h"
#import "WorkersListTableViewCell.h"
#import "ManagerHolidayVO.h"
#import "ManagerCenterHolidayVO.h"
#import "WorkerHolidayVO.h"
#import "WorkerHolidayDatesVO.h"

#import "MonthSelectCalendarViewController.h"
#import "WorkersHolidayCalendarViewController.h"
#import "FSCalendarCollectionView.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#define CELL_LIST_ID @"WorkerListCell"

@interface WorkerHolidaysCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance, PushNavigationDelegate> {
    NSMutableArray*listItems;
    NSMutableArray*calendarItems;
    NSMutableArray*datesArray;
    NSMutableArray*duplicateDatesArray;
    NSMutableArray*halfDatesArray;
    YBHud *hud;
    NSMutableArray*centerItems;
    NSMutableArray*allUsersData;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *searchView;
@property (weak, nonatomic) IBOutlet UIButton *searchButton;
@property (weak, nonatomic) IBOutlet UITextField *searchTextField;

@property (weak, nonatomic) IBOutlet UITextForm *centerTextField;
@property (weak, nonatomic) IBOutlet UITableView *workerTableView;
@property (weak, nonatomic) IBOutlet FSCalendar *calendar;
@property (nonatomic, assign) int centerNumber;
@property (weak, nonatomic) IBOutlet UIButton *calendarChangeButton;
@property (weak, nonatomic) IBOutlet UIButton *listChangeButton;

@property (strong, nonatomic) NSString *selectDate;
@property (strong, nonatomic) NSString *selectDateValue;
@property (strong, nonatomic) NSString *todayDayString;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;

@property (nonatomic, assign) int monthCount;
@property (nonatomic, assign) int originalCount;

@property (weak, nonatomic) IBOutlet UIButton *previousButton;
@property (weak, nonatomic) IBOutlet UILabel *monthNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *yearNumberLabel;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (nonatomic) BOOL calendarOn;

@property (strong, nonatomic) NSString *monthToPassNumber;
@property (strong, nonatomic) NSString *yearToPassNumber;

@property (weak, nonatomic) IBOutlet UILabel *fontMediumLabel;
@property (weak, nonatomic) IBOutlet UILabel *fontBoldLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property UITapGestureRecognizer *tapperCenter;

@end

@implementation WorkerHolidaysCalendarViewController

//LISTADO DE USUARIO DE USUARIO Y SU DIAS DE EMPALME

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    _centerNumber = 0;
    _monthCount = 0;
    _originalCount = 0;
    listItems = [[NSMutableArray alloc] init];
    centerItems = [[NSMutableArray alloc] init];
    calendarItems = [[NSMutableArray alloc] init];
    datesArray = [[NSMutableArray alloc] init];
    duplicateDatesArray = [[NSMutableArray alloc] init];
    _monthToPassNumber = [[NSString alloc] init];
    _yearToPassNumber = [[NSString alloc] init];
    allUsersData = [[NSMutableArray alloc] init];
    _workerTableView.delegate = self;
    _workerTableView.dataSource = self;
    _workerTableView.tableFooterView = [[UIView alloc] init];
    _workerTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _workerTableView.backgroundColor = [UIColor colorNamed:@"Vacaciones_Background_List"];
    _workerTableView.sectionHeaderHeight = 0;
    _workerTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        _workerTableView.sectionHeaderTopPadding = 0;
    }
    self.view.backgroundColor = [UIColor colorNamed:@"Vacaciones_Background_List"];
    [_listChangeButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarChangeButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
    // Android no usa el icono de calendario en esta pantalla
    [_calendarChangeButton setHidden:YES];
    // Alinear el icono de lista con el trailing del botón "siguiente mes"
    UIView *superView = _calendarChangeButton.superview;
    NSLayoutConstraint *linkConstraint = nil;
    for (NSLayoutConstraint *c in superView.constraints) {
        BOOL aMatches = (c.firstItem == _calendarChangeButton && c.firstAttribute == NSLayoutAttributeLeading &&
                         c.secondItem == _listChangeButton && c.secondAttribute == NSLayoutAttributeTrailing);
        BOOL bMatches = (c.firstItem == _listChangeButton && c.firstAttribute == NSLayoutAttributeTrailing &&
                         c.secondItem == _calendarChangeButton && c.secondAttribute == NSLayoutAttributeLeading);
        if (aMatches || bMatches) { linkConstraint = c; break; }
    }
    if (linkConstraint) [linkConstraint setActive:NO];
    [NSLayoutConstraint activateConstraints:@[
        [_listChangeButton.trailingAnchor constraintEqualToAnchor:_nextButton.trailingAnchor]
    ]];
    UIImage* sourceImage = [UIImage imageNamed:@"Shape 1"];
    
    UIImage* flippedImage = [UIImage imageWithCGImage:sourceImage.CGImage
                                                scale:sourceImage.scale
                                          orientation:UIImageOrientationUpMirrored];
    [_nextButton setImage:flippedImage forState:UIControlStateNormal];
    
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _tapperCenter = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperCenter setNumberOfTouchesRequired:1];
    _tapperCenter.cancelsTouchesInView = NO;
    [_centerTextField addGestureRecognizer:_tapperCenter];
    _searchTextField.delegate = self;
    _searchTextField.returnKeyType = UIReturnKeyDone;
    
    //CONFIGURACIÓN CALENDARIO
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendar setLocale:locale];
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _selectDate = [[NSString alloc] init];
    _selectDateValue = [[NSString alloc] init];
    _todayDayString = [[NSString alloc] init];
    _calendar.dataSource = self;
    _calendar.delegate = self;
    _calendar.layer.cornerRadius = 5;
    UIFont *font = _fontBoldLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _calendar.appearance.headerTitleFont = [font fontWithSize:14];
    _calendar.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendar.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendar.firstWeekday = 2;
    NSDate *now = [NSDate date];
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:now];
    _yearNumberLabel.text = year;
    _yearToPassNumber = year;
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:now];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:now];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
    _monthToPassNumber = monthNumber;
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    _originalCount = [monthNumber intValue] *-1;
    _dateFormatter1.dateFormat = @"yyyy/MM/dd";
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:now];
    formatter.locale = [NSLocale currentLocale];
    _monthNameLabel.text = [monthName capitalizedString];
//    [_calendar selectDate:now scrollToDate:YES];
    [_calendar setCurrentPage:now];
    _calendar.today = nil;
    _calendar.appearance.headerTitleColor = [UIColor clearColor];
    _calendar.placeholderType = FSCalendarPlaceholderTypeNone;
    _calendar.clipsToBounds = YES;
    [_calendar setScrollEnabled:NO];
    manager = [SDWebImageDownloader sharedDownloader];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    [manager setValue:[NSString stringWithFormat:@"Bearer %@", token ]  forHTTPHeaderField:@"Authorization"];


}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    int chatOn = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"chatHome"];
    if (chatOn == 1) {
        [_chatButton setHidden:NO];
    } else {
        [_chatButton setHidden:YES];
    }
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    [_searchTextField setText:@""];
    [self clearTextFieldValidation];
    
    NSDate *now = [NSDate date];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:now];
    formatter.locale = [NSLocale currentLocale];
    _monthNameLabel.text = [monthName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
    _originalCount = [monthNumber intValue] *-1;
    [_workerTableView setHidden:NO];
    [_calendar setHidden:YES];
    [_previousButton setHidden:NO];
    [_monthNameLabel setHidden:NO];
    [_yearNumberLabel setHidden:NO];
    [_nextButton setHidden:NO];
    [listItems removeAllObjects];
    [calendarItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateDatesArray removeAllObjects];
    [allUsersData removeAllObjects];
    [_workerTableView reloadData];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    if (_monthCount > 0) {
        [listItems removeAllObjects];
        [calendarItems removeAllObjects];
        [datesArray removeAllObjects];
        [duplicateDatesArray removeAllObjects];
        [allUsersData removeAllObjects];
        [_workerTableView reloadData];
        [_calendar reloadData];
        NSCalendar *cal = [NSCalendar currentCalendar];
        NSDate *someDate = [cal dateByAddingUnit:NSCalendarUnitMonth value:_monthCount toDate:[NSDate date] options:0];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        [formatter setDateFormat:@"yyyy"];
        NSString *year = [formatter stringFromDate:someDate];
        _yearNumberLabel.text = year;
        _yearToPassNumber = year;
        [formatter setDateFormat:@"dd"];
        NSString *day = [formatter stringFromDate:someDate];
        [formatter setDateFormat:@"MM"];
        NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:someDate]];
        _monthToPassNumber = monthNumber;
        _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:someDate];
        formatter.locale = [NSLocale currentLocale];
        _monthNameLabel.text = [monthName capitalizedString];
        [_calendar setCurrentPage:someDate];
        [self loadCalendarData];
    } else {
        _monthCount = 0;
//        _originalCount = 0;
        [self connected];
    }
    [_listChangeButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarChangeButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)changeToListAction:(id)sender {
    [_workerTableView setHidden:NO];
    [_calendar setHidden:YES];
    [_previousButton setHidden:NO];
    [_monthNameLabel setHidden:NO];
    [_yearNumberLabel setHidden:NO];
    [_nextButton setHidden:NO];
    [_listChangeButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarChangeButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
    _calendarOn = NO;
}

- (IBAction)changeToCalendarAction:(id)sender {
    _calendarOn = YES;
    [_workerTableView setHidden:YES];
    [_calendar setHidden:NO];
    [_listChangeButton setImage:[UIImage imageNamed:@"icn_list_inactive"] forState:UIControlStateNormal];
    [_calendarChangeButton setImage:[UIImage imageNamed:@"icn_calendar"] forState:UIControlStateNormal];
}

- (IBAction)searchAction:(id)sender {
    [self searchName];
}

- (IBAction)previousMonthAction:(id)sender {
    if (_originalCount < _monthCount) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        _monthCount = _monthCount - 1;
        [listItems removeAllObjects];
        [calendarItems removeAllObjects];
        [datesArray removeAllObjects];
        [duplicateDatesArray removeAllObjects];
        [allUsersData removeAllObjects];
        [_workerTableView reloadData];
        NSCalendar *cal = [NSCalendar currentCalendar];
        NSDate *someDate = [cal dateByAddingUnit:NSCalendarUnitMonth value:_monthCount toDate:[NSDate date] options:0];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        [formatter setDateFormat:@"yyyy"];
        NSString *year = [formatter stringFromDate:someDate];
        _yearNumberLabel.text = year;
        _yearToPassNumber = year;
        [formatter setDateFormat:@"dd"];
        NSString *day = [formatter stringFromDate:someDate];
        [formatter setDateFormat:@"MM"];
        NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:someDate]];
        _monthToPassNumber = monthNumber;
        _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:someDate];
        formatter.locale = [NSLocale currentLocale];
        _monthNameLabel.text = [monthName capitalizedString];
        [_calendar setCurrentPage:someDate];
        [self loadCalendarData];
    }
}

- (IBAction)nextMonthAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    
    _monthCount = _monthCount + 1;
    [listItems removeAllObjects];
    [calendarItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateDatesArray removeAllObjects];
    [allUsersData removeAllObjects];
    [_workerTableView reloadData];
    [_calendar reloadData];
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDate *someDate = [cal dateByAddingUnit:NSCalendarUnitMonth value:_monthCount toDate:[NSDate date] options:0];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:someDate];
    _yearNumberLabel.text = year;
    _yearToPassNumber = year;
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:someDate];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:someDate]];
    _monthToPassNumber = monthNumber;
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:someDate];
    formatter.locale = [NSLocale currentLocale];
    _monthNameLabel.text = [monthName capitalizedString];
    [_calendar setCurrentPage:someDate];
    [self loadCalendarData];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones calendario"];
}

-(void)dissmissModal {
    action.delegate = self;
    [action closeChatWithAnimation:self];
    [action checkChat];
}

- (void)onGoingChat:(BOOL)check {
    if (check == YES) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
}

- (void)checkPush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

-(void)updatePush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

- (void)openNavigation:(AlertMessageVO *)alert {
    
}

-(void)clearTextFieldValidation {
    [self.searchTextField.layer setBorderColor:[UIColor grayColor].CGColor];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
       [self openOptions:1 andMessage:centerItems];
    }];
    [handle handleSingleTap:sender];
}

-(void) openOptions:(int)idType andMessage:(NSMutableArray*)arrayData {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = arrayData;
        alert.idType = idType;
        alert.fromManagerList = YES;
        alert.delegate = self;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

-(void)getOption:(NSString*)option idType:(int)idType; {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _centerTextField.text = option;
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDate *now = [cal dateByAddingUnit:NSCalendarUnitMonth value:_monthCount toDate:[NSDate date] options:0];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:now];
    _yearNumberLabel.text = year;
    _yearToPassNumber = year;
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:now];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
    _monthToPassNumber = monthNumber;
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:now];
    formatter.locale = [NSLocale currentLocale];
    _monthNameLabel.text = [monthName capitalizedString];
    [listItems removeAllObjects];
    [allUsersData removeAllObjects];
    [calendarItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateDatesArray removeAllObjects];
    [_workerTableView reloadData];
    [_calendar reloadData];
    _centerNumber = idType;
    [self loadCalendarData];
}

//DELEGADOS DE TEXTFIELDS
-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField.returnKeyType != UIReturnKeyNext) {
        [textField resignFirstResponder];
        [self searchName];
    }
    return NO;
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        } else {
            if (string.length == 0) {
                if (textField.text.length == 1) {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [textField resignFirstResponder];
                    });
                    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                    [hud showInView:self.view animated:YES];
                    [listItems removeAllObjects];
                    [calendarItems removeAllObjects];
                    [datesArray removeAllObjects];
                    [duplicateDatesArray removeAllObjects];
                    [allUsersData removeAllObjects];
                    [_workerTableView reloadData];
                    NSDate *now = [NSDate date];
                    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                    [formatter setDateFormat:@"yyyy"];
                    NSString *year = [formatter stringFromDate:now];
                    _yearNumberLabel.text = year;
                    _yearToPassNumber = year;
                    [formatter setDateFormat:@"MM"];
                    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
                    _originalCount = [monthNumber intValue] *-1;
                    _monthCount = 0;
                    _monthToPassNumber = monthNumber;
                    [formatter setDateFormat:@"MMMM"];
                    NSString *monthName = [formatter stringFromDate:now];
                    formatter.locale = [NSLocale currentLocale];
                    _monthNameLabel.text = [monthName capitalizedString];
                    [self startService];
                }
                return YES;
            }
        }
    }
    return YES;
}

//METODO DE BUSQUEDA

- (void)searchName {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [listItems removeAllObjects];
    [calendarItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateDatesArray removeAllObjects];
    [allUsersData removeAllObjects];
    [_workerTableView reloadData];
    [self loadCalendarData];
}

#pragma mark - Styles

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
    _headerView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _headerView.layer.shadowOffset = CGSizeMake(0, 2);
    _headerView.layer.shadowOpacity = 0.12;
    _headerView.layer.shadowRadius = 4;

    // Mismo diseño que el buscador de "Solicitud de vacaciones"
    _searchView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _searchView.layer.cornerRadius = 8;
    _searchView.layer.borderWidth = 1;
    _searchView.layer.borderColor = [UIColor colorWithRed:0.88f green:0.88f blue:0.88f alpha:1.0f].CGColor;
    _searchView.layer.shadowOpacity = 0;

    // Placeholder en gris (como ManagerListViewController), no azul
    NSString *placeholder = _searchTextField.placeholder ?: @"Busca por nombre de colaborador";
    _searchTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:placeholder
        attributes:@{NSForegroundColorAttributeName: [UIColor colorWithRed:0.6 green:0.6 blue:0.6 alpha:1.0]}];
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

//DELEGADOS DE TABLEVIEW
- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return listItems.count;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row < (NSInteger)listItems.count) {
        ManagerHolidayVO *vo = listItems[indexPath.row];
        return vo.nom_estatus.length > 0 ? 86 : 62;
    }
    return 62;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.row withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    ManagerHolidayVO *holidayVO = listItems[indexPath.row];
    WorkersHolidayCalendarViewController *navigation = [[WorkersHolidayCalendarViewController alloc]initWithNibName:@"WorkersHolidayCalendarViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = holidayVO;
    navigation.duplicateItems = duplicateDatesArray;
    navigation.monthStringActual = _monthToPassNumber;
    navigation.yearStringActual = _yearToPassNumber;
    [self.navigationController pushViewController:navigation animated:YES];
}

//Configuracion de la celda (mismo diseño que AdditionalDaysListViewController)
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"WorkersListTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    WorkersListTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[WorkersListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    ManagerHolidayVO *holidayVO = listItems[position];

    // Cell transparente — el fondo gris del table se ve como espacio entre cards
    listCell.backgroundColor = [UIColor clearColor];
    listCell.contentView.backgroundColor = [UIColor clearColor];
    listCell.layer.shadowOpacity = 0;

    // Card blanco con sombra (usando Auto Layout)
    static NSInteger cardTag = 88882;
    static CGFloat topMargin = 10;
    UIView *cardView = [listCell.contentView viewWithTag:cardTag];
    if (!cardView) {
        cardView = [[UIView alloc] init];
        cardView.tag = cardTag;
        cardView.translatesAutoresizingMaskIntoConstraints = NO;
        cardView.backgroundColor = [UIColor colorNamed:@"Background body"];
        cardView.layer.cornerRadius = 6;
        cardView.layer.shadowColor = [UIColor blackColor].CGColor;
        cardView.layer.shadowOffset = CGSizeMake(0, 1);
        cardView.layer.shadowRadius = 2.0;
        cardView.layer.shadowOpacity = 0.1;
        cardView.layer.masksToBounds = NO;
        [listCell.contentView insertSubview:cardView atIndex:0];
        [NSLayoutConstraint activateConstraints:@[
            [cardView.leadingAnchor constraintEqualToAnchor:listCell.contentView.leadingAnchor],
            [cardView.trailingAnchor constraintEqualToAnchor:listCell.contentView.trailingAnchor],
            [cardView.topAnchor constraintEqualToAnchor:listCell.contentView.topAnchor constant:topMargin],
            [cardView.bottomAnchor constraintEqualToAnchor:listCell.contentView.bottomAnchor],
        ]];
    }

    BOOL hasStatus = holidayVO.nom_estatus.length > 0;
    CGFloat cardHeight = hasStatus ? 76 : 52;

    // Centrar la foto verticalmente dentro del card (no del row completo)
    for (NSLayoutConstraint *c in listCell.contentView.constraints) {
        if (c.firstItem == listCell.workersProfileImage && c.firstAttribute == NSLayoutAttributeCenterY) {
            c.constant = topMargin / 2.0;
            break;
        }
    }

    listCell.workersNameLabel.text = [holidayVO.nom_empleado capitalizedString];
    listCell.workersNameLabel.font = [UIFont fontWithName:@"Circular-Bold" size:16];
    listCell.workersNameLabel.textColor = [UIColor colorNamed:@"Vacaciones_Text_Name"];

    // Pill de status (ej. "Pendiente")
    listCell.statusLabel.text = holidayVO.nom_estatus;
    [listCell.statusLabel setHidden:!hasStatus];
    if (hasStatus) {
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:holidayVO.colorletra];
        listCell.statusLabel.textColor = [UIColor blackColor];
        listCell.statusLabel.clipsToBounds = YES;
        listCell.statusLabel.layer.cornerRadius = 11.5;
        NSUInteger statusLen = listCell.statusLabel.text.length;
        if (statusLen <= 9) {
            listCell.statusLabelWidthConstraint.constant = 80;
        } else if (statusLen <= 15) {
            listCell.statusLabelWidthConstraint.constant = 105;
        } else {
            listCell.statusLabelWidthConstraint.constant = 130;
        }
        listCell.workersNameTopConstraint.constant = topMargin + (cardHeight - 49) / 2.0;
    } else {
        listCell.workersNameTopConstraint.constant = topMargin + (cardHeight - 20) / 2.0;
    }

    // Dot anaranjado a la izquierda, centrado verticalmente con la foto
    [listCell.markLabel setHidden:NO];
    listCell.markLabel.backgroundColor = [UIColor colorWithRed:(232/255.f) green:(112/255.f) blue:(82/255.f) alpha:1.0];
    // Reemplazar el constraint top del XIB por centerY = foto.centerY
    static NSInteger markCenterTag = 99971;
    if (![listCell.markLabel.superview viewWithTag:markCenterTag]) {
        NSLayoutConstraint *markTopC = nil;
        for (NSLayoutConstraint *c in listCell.contentView.constraints) {
            if (c.firstItem == listCell.markLabel && c.firstAttribute == NSLayoutAttributeTop &&
                c.secondItem == listCell.contentView && c.secondAttribute == NSLayoutAttributeTop) {
                markTopC = c; break;
            }
        }
        if (markTopC) [markTopC setActive:NO];
        NSLayoutConstraint *centerC = [listCell.markLabel.centerYAnchor constraintEqualToAnchor:listCell.workersProfileImage.centerYAnchor];
        centerC.identifier = @"markCenterY";
        [centerC setActive:YES];
        // Marcamos con un tag invisible para no repetir el setup en cada reuse
        UIView *marker = [[UIView alloc] init];
        marker.tag = markCenterTag;
        marker.hidden = YES;
        [listCell.markLabel.superview addSubview:marker];
    }

    // Cargar foto vía endpoint (no por URL): patrón de AdditionalDaysListViewController
    [self bindPhotoForCell:listCell withVO:holidayVO];

    return listCell;
}

#pragma mark - Photo Loading (mismo patrón que AdditionalDaysListViewController)

-(void)bindPhotoForCell:(WorkersListTableViewCell *)cell withVO:(ManagerHolidayVO *)vo {
    cell.workersProfileImage.backgroundColor = [UIColor clearColor];

    NSString *personId = vo.personId;
    if (personId.length == 0) {
        [cell.workersProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];
        return;
    }

    EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
    if (vo.fotoperfil.length > 0) {
        [cache storeBase64:vo.fotoperfil forPersonId:personId];
    }

    UIImage *cached = [cache cachedImageForPersonId:personId];
    if (cached) {
        [cell.workersProfileImage setImage:cached];
        return;
    }

    [cell.workersProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];
    __weak typeof(self) weakSelf = self;
    [cache imageForPersonId:personId completion:^(UIImage * _Nullable image) {
        if (!image) return;
        typeof(self) strongSelf = weakSelf;
        if (!strongSelf) return;
        for (UITableViewCell *visibleCell in strongSelf->_workerTableView.visibleCells) {
            NSIndexPath *ip = [strongSelf->_workerTableView indexPathForCell:visibleCell];
            if (!ip || ip.row >= (NSInteger)strongSelf->listItems.count) continue;
            ManagerHolidayVO *item = strongSelf->listItems[ip.row];
            if ([item.personId isEqualToString:personId]) {
                WorkersListTableViewCell *wCell = (WorkersListTableViewCell *)visibleCell;
                [wCell.workersProfileImage setImage:image];
            }
        }
    }];
}

#pragma mark - WS

-(NSString *)holidayManagerPersonId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
}

-(NSString *)holidayManagerAssignmentId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"] ?: @"");
}

//LLAMADO DE SERVICIO

-(void)startService {
    NSString *personId = [self holidayManagerPersonId];
    NSString *assignmentId = [self holidayManagerAssignmentId];
    [ManagerHolidaysWS getDepartmentsWithPersonId:personId assignmentId:assignmentId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([meta.status isEqualToString:@"ERROR"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            NSDictionary *response = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSArray *centros = response[@"centros"];
            NSMutableArray *resultCentersArray = [[NSMutableArray alloc] init];
            if (centros.count > 0) {
                for (int i = 0; i < (int)centros.count; i++) {
                    ManagerHolidayVO *vo = [Parser tryParseData:centros[i] toObjectOfClass:[ManagerHolidayVO class]];
                    [resultCentersArray addObject:vo];
                    if (i == 0) {
                        _centerTextField.text = vo.nom_centro;
                        _centerNumber = vo.num_centro;
                    }
                }
                centerItems = resultCentersArray;
                if (centros.count == 1) {
                    [_centerTextField setUserInteractionEnabled:NO];
                }
            }
            NSString *clv = [NSString stringWithFormat:@"%@", response[@"clv_mensaje"] ?: @"0"];
            if ([clv isEqualToString:@"1"]) {
                [hud dismiss];
                NSString *message = [Utils messageOrDefault:response[@"des_mensaje"] fallback:@"No hay información disponible en este momento, intente más tarde"];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            [self loadCalendarData];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)loadCalendarData {
    NSInteger month = [_monthToPassNumber integerValue];
    NSInteger year = [_yearToPassNumber integerValue];
    if (month <= 0 || year <= 0) {
        NSDate *now = [NSDate date];
        NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
        [fmt setDateFormat:@"yyyy"]; year = [[fmt stringFromDate:now] integerValue];
        [fmt setDateFormat:@"MM"];   month = [[fmt stringFromDate:now] integerValue];
    }
    NSString *managerId = [self holidayManagerPersonId];
    NSString *departmentId = _centerNumber > 0 ? [NSString stringWithFormat:@"%d", _centerNumber] : nil;
    NSString *query = _searchTextField.text ?: @"";
    [ManagerHolidaysWS getCalendarTeamDataWithMonth:month year:year managerId:managerId departmentId:departmentId query:query successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self parseCalendarTeamData:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)parseCalendarTeamData:(id)data {
    BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([meta.status isEqualToString:@"ERROR"]) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }
    id responseRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
    NSArray *empleadosArr = nil;
    NSArray *periodosArr = nil;
    NSString *desMensaje = @"";

    if ([responseRaw isKindOfClass:[NSArray class]]) {
        // Respuesta directa de empleados (sin periodos)
        empleadosArr = (NSArray *)responseRaw;
    } else if ([responseRaw isKindOfClass:[NSDictionary class]]) {
        NSDictionary *dict = (NSDictionary *)responseRaw;
        id emp = dict[@"empleados"];
        id per = dict[@"periodos"];
        if ([emp isKindOfClass:[NSArray class]]) empleadosArr = (NSArray *)emp;
        if ([per isKindOfClass:[NSArray class]]) periodosArr = (NSArray *)per;
        id mensajeObj = dict[@"des_mensaje"];
        if ([mensajeObj isKindOfClass:[NSString class]]) desMensaje = (NSString *)mensajeObj;
    }

    [listItems removeAllObjects];
    [calendarItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateDatesArray removeAllObjects];
    [allUsersData removeAllObjects];

    if (periodosArr.count > 0) {
        // Hay periodos: construir listItems agrupando por num_empleado, mark splice
        NSMutableSet *seen = [NSMutableSet set];
        for (NSDictionary *p in periodosArr) {
            if (![p isKindOfClass:[NSDictionary class]]) continue;
            // Periodo individual para calendario
            WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
            datesVO.fec_ini = [NSString stringWithFormat:@"%@", p[@"fec_ini"] ?: @""];
            datesVO.fec_fin = [NSString stringWithFormat:@"%@", p[@"fec_fin"] ?: @""];
            datesVO.color = [NSString stringWithFormat:@"%@", p[@"color"] ?: @""];
            datesVO.num_dias = [NSString stringWithFormat:@"%@", p[@"num_dias"] ?: @"0"];
            NSNumber *iduStatus = p[@"idu_estatus"];
            datesVO.idu_estatus = [iduStatus isKindOfClass:[NSNumber class]] ? [iduStatus intValue] : 0;
            id folioRaw = p[@"idu_folio"];
            datesVO.idu_folio = [folioRaw isKindOfClass:[NSNumber class]] ? [(NSNumber *)folioRaw longLongValue] : [[NSString stringWithFormat:@"%@", folioRaw] longLongValue];
            datesVO.nom_estatus = [NSString stringWithFormat:@"%@", p[@"nom_estatus"] ?: @""];
            NSNumber *iduMarca = p[@"idu_marca"];
            datesVO.idu_marca = [iduMarca isKindOfClass:[NSNumber class]] ? [iduMarca intValue] : 0;
            // Fechas reales y medios días del periodo (absenceDates/halfDayDates si el servicio los envía)
            [WorkerHolidayWS applyRealDatesFromPeriod:p toDatesVO:datesVO];
            [calendarItems addObject:datesVO];

            NSString *numEmp = [NSString stringWithFormat:@"%@", p[@"num_empleado"] ?: @"0"];
            if ([seen containsObject:numEmp]) {
                // ya existe: actualizar idu_marca si trae ver_marca
                NSArray *verMarca = p[@"ver_marca"];
                if ([verMarca isKindOfClass:[NSArray class]] && verMarca.count > 0) {
                    for (ManagerHolidayVO *existing in listItems) {
                        if (existing.num_empleado == [numEmp intValue]) existing.idu_marca = 1;
                    }
                }
                continue;
            }
            [seen addObject:numEmp];
            ManagerHolidayVO *listVO = [[ManagerHolidayVO alloc] init];
            listVO.nom_empleado = [NSString stringWithFormat:@"%@", p[@"nom_empleado"] ?: @""];
            listVO.num_empleado = [numEmp intValue];
            listVO.fotoperfil = [NSString stringWithFormat:@"%@", p[@"fotoperfil"] ?: @""];
            listVO.idu_estatus = datesVO.idu_estatus;
            listVO.idu_folio = datesVO.idu_folio;
            listVO.fec_ini = datesVO.fec_ini;
            listVO.fec_fin = datesVO.fec_fin;
            NSArray *verMarca = p[@"ver_marca"];
            listVO.idu_marca = ([verMarca isKindOfClass:[NSArray class]] && verMarca.count > 0) ? 1 : 0;
            listVO.personId = [NSString stringWithFormat:@"%@", p[@"personId"] ?: @""];
            listVO.assignmentId = [NSString stringWithFormat:@"%@", p[@"assignmentId"] ?: @""];
            listVO.legalEntityId = [NSString stringWithFormat:@"%@", p[@"legalEntityId"] ?: @""];
            [listItems addObject:listVO];
            [allUsersData addObject:listVO];
        }
        [self getDuplicateDates];
    } else if (empleadosArr.count > 0) {
        // Solo empleados (sin periodos)
        for (NSDictionary *e in empleadosArr) {
            if (![e isKindOfClass:[NSDictionary class]]) continue;
            ManagerHolidayVO *vo = [[ManagerHolidayVO alloc] init];
            vo.nom_empleado = [NSString stringWithFormat:@"%@", (e[@"displayName"] ?: e[@"nom_empleado"]) ?: @""];
            id workerNumRaw = e[@"workerNumber"] ?: e[@"num_empleado"];
            vo.num_empleado = [workerNumRaw isKindOfClass:[NSNumber class]] ? [workerNumRaw intValue] : [[NSString stringWithFormat:@"%@", workerNumRaw] intValue];
            vo.fotoperfil = [NSString stringWithFormat:@"%@", (e[@"photo"] ?: e[@"fotoperfil"]) ?: @""];
            vo.personId = [NSString stringWithFormat:@"%@", e[@"personId"] ?: @""];
            vo.assignmentId = [NSString stringWithFormat:@"%@", e[@"assignmentId"] ?: @""];
            vo.legalEntityId = [NSString stringWithFormat:@"%@", e[@"legalEntityId"] ?: @""];
            vo.idu_marca = 0;
            [listItems addObject:vo];
            [allUsersData addObject:vo];
        }
    } else if (desMensaje.length > 0) {
        [self showNewAlertWithImage:@"Atención" andMessage:desMensaje titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
    }

    [_workerTableView reloadData];
    [_calendar reloadData];
    if (_calendarOn) {
        [_calendar setHidden:NO];
    } else {
        [_workerTableView setHidden:NO];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)managerCalendar:(NSString *)employeNumber option:(NSString *)optionNumber query:(NSString *)queryNumber managerNumber:(NSString *)managerNumber center:(NSString *)centersNumber replacementNumber:(NSString *)replacementNumber startDate:(NSString *)startDate endDate:(NSString *)endDate workerName:(NSString *)workerName monthNumber:(NSString *)monthNumber yearNumber:(NSString *)yearNumber typeRequest:(NSString *)typeRequest {
    [ManagerHolidaysWS managerCalendar:employeNumber option:optionNumber query:queryNumber managerNumber:managerNumber center:centersNumber replacementNumber:replacementNumber startDate:startDate endDate:endDate workerName:workerName monthNumber:monthNumber yearNumber:yearNumber typeRequest:(NSString *)typeRequest successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self  presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    if ([errorCode isEqualToString:@"-6"]) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation logOutNavigation:self.navigationController];
                    } else {
                        [self.navigationController popViewControllerAnimated:YES];
                    }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            if ([optionNumber isEqualToString:@"6"]) {
                NSMutableArray *resultCentersArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultCenter = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"centros"];
                
                NSString *centerNumber;
                if (resultCenter.count > 0) {
                    for(int i=0;i<resultCenter.count;i++) {
                        ManagerHolidayVO *holidayVO = [[ManagerHolidayVO alloc] init];
                        holidayVO = [Parser tryParseData:resultCenter[i] toObjectOfClass:[ManagerHolidayVO class]];
                        [resultCentersArray addObject:holidayVO];
                        if (i == 0) {
                            _centerTextField.text = holidayVO.nom_centro;
                            _centerNumber = holidayVO.num_centro;
                            centerNumber = [NSString stringWithFormat:@"%d", holidayVO.num_centro];
                        }
                    }
                    centerItems = resultCentersArray;
                    if (resultCenter.count == 1) {
                        [_centerTextField setUserInteractionEnabled:NO];
                    }
                }
                NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"clv_mensaje"]];
                
                if ([clv isEqualToString:@"1"]) {
                    [hud dismiss];
                    NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                }
                NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                NSDate *now = [NSDate date];
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                [formatter setDateFormat:@"yyyy"];
                NSString *year = [formatter stringFromDate:now];
                [formatter setDateFormat:@"EEEE"];
                [formatter setDateFormat:@"MM"];
                NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
                
                [self managerCalendar:nil option:@"19" query:nil managerNumber:idUser center:centerNumber replacementNumber:nil startDate:nil endDate:nil workerName:@"" monthNumber:monthNumber yearNumber:year typeRequest:nil];
            } else if ([optionNumber isEqualToString:@"20"]){
                
                
                NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"clv_mensaje"]];
                
                if ([clv isEqualToString:@"1"]) {
                    [hud dismiss];
                    NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                } else {
                    NSMutableArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"empleados"];
                    NSString *name = [NSString stringWithFormat:@"%@", [result[0] objectForKey:@"nom_empleado"]];
                    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                    NSDate *now = [NSDate date];
                    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                    [formatter setDateFormat:@"yyyy"];
                    NSString *year = [formatter stringFromDate:now];
                    [formatter setDateFormat:@"EEEE"];
                    [formatter setDateFormat:@"MM"];
                    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
                    [self managerCalendar:nil option:@"19" query:nil managerNumber:idUser center:[NSString stringWithFormat:@"%d", _centerNumber] replacementNumber:nil startDate:nil endDate:nil workerName:name monthNumber:monthNumber yearNumber:year typeRequest:nil];
                }
                
            } else {
                NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSMutableArray *results = [[NSMutableArray alloc] init];
                
//                [hud dismiss];
                NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                if (message != nil && ![message isEqualToString:@""]) {
                    [self showNewAlertWithImage:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
                } else {
                    WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
                    holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
                    NSMutableArray *ops = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"periodos"];
                    if (ops.count > 0) {
                        [holidayVO.periodos removeAllObjects];
                        for(int i=0;i<ops.count;i++) {
                            WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
                            
                            datesVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];
                            datesVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                            datesVO.color = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color"]];
                            datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                            NSNumber *iduStatus = [ops[i] valueForKey:@"idu_estatus"];
                            datesVO.idu_estatus = [iduStatus intValue];
                            NSNumber *iduFolio = [ops[i] valueForKey:@"idu_folio"];
                            datesVO.idu_folio = [iduFolio intValue];
                            datesVO.nom_estatus = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_estatus"]];
                            datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                            datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                            datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                            NSNumber *iduMarca = [ops[i] valueForKey:@"idu_marca"];
                            datesVO.idu_marca = [iduMarca intValue];
                            [WorkerHolidayWS applyRealDatesFromPeriod:ops[i] toDatesVO:datesVO];
                            [calendarItems addObject: datesVO];
                            ManagerHolidayVO *listVO = [[ManagerHolidayVO alloc] init];
                            listVO.nom_empleado = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_empleado"]];
                            NSNumber *numEpleado = [ops[i] valueForKey:@"num_empleado"];
                            if ([results containsObject:listVO.nom_empleado]) {
                                NSMutableArray *marcaArray = [ops[i] valueForKey:@"ver_marca"];
                                if (marcaArray.count > 0 ) {
                                    listVO.num_empleado = [numEpleado intValue];
                                    listVO.fotoperfil = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fotoperfil"]];
                                    listVO.idu_estatus =  [iduStatus intValue];
                                    listVO.idu_folio =  [iduFolio intValue];
                                    listVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];;
                                    listVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                                    listVO.idu_marca = [iduMarca intValue];
                                    NSUInteger i = [results indexOfObject: listVO.nom_empleado];
                                    [listItems replaceObjectAtIndex:i withObject:listVO];
                                    [allUsersData addObject: listVO];
                                } else {
                                    listVO.num_empleado = [numEpleado intValue];
                                    listVO.fotoperfil = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fotoperfil"]];
                                    listVO.idu_estatus =  [iduStatus intValue];
                                    listVO.idu_folio =  [iduFolio intValue];
                                    listVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];;
                                    listVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                                    listVO.idu_marca = [iduMarca intValue];
                                    [allUsersData addObject: listVO];
                                }
                            } else {
                                [results addObject:[NSString stringWithFormat:@"%@", listVO.nom_empleado]];
                                listVO.num_empleado = [numEpleado intValue];
                                listVO.fotoperfil = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fotoperfil"]];
                                listVO.idu_estatus =  [iduStatus intValue];
                                listVO.idu_folio =  [iduFolio intValue];
                                listVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];;
                                listVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                                listVO.idu_marca = [iduMarca intValue];
                                [listItems addObject: listVO];
                                [allUsersData addObject: listVO];
                            }
                        }
                        [self getDuplicateDates];
                        [_workerTableView reloadData];
//                        [_workerTableView performSelectorOnMainThread:@selector(reloadData) withObject:nil waitUntilDone:YES];
                        if (_calendarOn == YES) {
                            [_calendar setHidden:NO];
                        } else {
                            [_workerTableView setHidden:NO];
                        }
                    }
                }        
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                });
            }
      
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:NO completion:nil];
    }];
}

-(void) showNewAlertWithImage:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        alert.newStyle = YES;
        [alert setAcceptBlock:accept];
        [alert setCancelBlock:cancel];
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert buttonCancelHidden];
        [alert letterSendDownloadImage];
        UIFont *font = alert.lblMessage.font;
        alert.lblMessageHeightCheck.constant = 51;
        if (IS_IPHONE_5) {
            alert.lblMessage.font = [font fontWithSize:12];
        } else {
            alert.lblMessage.font = [font fontWithSize:14];
        }
        alert.lblMessage.text = message;
        [alert titleHidden];
        [alert.alertImage setImage:[UIImage imageNamed: @"icnError"]];
        [hud dismiss];
    });
}

-(void)backNavigation {
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu) {
        LogOutHelper *navigation = [[LogOutHelper alloc] init];
        [navigation backNavigationForMenu:self.navigationController];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

//Calendar DUPLICADOS

-(void)getDuplicateDates {
    // Se pintan solo las fechas reales de cada periodo (un periodo reagendado puede tener huecos, ej. 13 y 18);
    // sin ese dato todo el rango, incluido el último día.
    NSMutableSet *fullDays = [[NSMutableSet alloc] init];
    NSMutableSet *halfDays = [[NSMutableSet alloc] init];
    for(int i=0;i<calendarItems.count;i++) {
        WorkerHolidayDatesVO *datesVO = calendarItems[i];
        NSArray *periodDays = [WorkerHolidayWS realDaysOfPeriod:datesVO format:@"dd-MM-yyyy"];
        NSArray *periodHalfDays = [WorkerHolidayWS halfDaysOfPeriod:datesVO format:@"dd-MM-yyyy"];
        for (NSString *periodDay in periodDays) {
            [datesArray addObject:periodDay];
            if ([periodHalfDays containsObject:periodDay]) {
                [halfDays addObject:periodDay];
            } else {
                [fullDays addObject:periodDay];
            }
        }
    }
    // Medio día: solo si en todos los periodos que lo incluyen es medio día (se pinta solo con borde)
    [halfDays minusSet:fullDays];
    halfDatesArray = [NSMutableArray arrayWithArray:[halfDays allObjects]];

    NSOrderedSet *orderedSet = [NSOrderedSet orderedSetWithArray:datesArray];
    for(int k=0;k<orderedSet.array.count;k++) {
        int duplicates = 0;
        NSString *date = orderedSet.array[k];
        for(int l=0;l<datesArray.count;l++) {
            if ([date containsString:datesArray[l]]) {
                duplicates = duplicates + 1;
                if (duplicates > 1) {
                    [duplicateDatesArray addObject:datesArray[l]];
                    duplicates = 0;
                }
            }
        }
    }
    NSOrderedSet *orderedSetDuplicates = [NSOrderedSet orderedSetWithArray:duplicateDatesArray];
    [duplicateDatesArray removeAllObjects];
    for(int m=0;m<orderedSetDuplicates.array.count;m++) {
        [duplicateDatesArray addObject:orderedSetDuplicates.array[m]];
    }
    
    [_calendar reloadData];
}

#pragma mark - Calendar Actions
//DELEGADOS DE CALENDARIO, FECHAS MINIMAS Y MAXIMAS

- (IBAction)listChangeAction:(id)sender {
}

- (IBAction)calendarChangeAction:(id)sender {
}

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    NSDate *currentYear=[[NSDate alloc]init];
    currentYear=[NSDate date];
    NSDateFormatter *formatter1 = [[NSDateFormatter alloc] init];
    [formatter1 setDateFormat:@"yyyy"];
    NSString *currentYearString = [formatter1 stringFromDate:currentYear];
    
    //Get first date of current year
    NSString *firstDateString=[NSString stringWithFormat:@"01-01-%@",currentYearString];
    NSDateFormatter *formatter2 = [[NSDateFormatter alloc] init];
    [formatter2 setDateFormat:@"dd-MM-yyyy"];
    NSDate *firstDate = [[NSDate alloc]init];
    firstDate = [formatter2 dateFromString:firstDateString];
    
    return firstDate;
//    return [self.dateFormatter1 dateFromString:_todayDayString];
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
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:someDate]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    return [self.dateFormatter1 dateFromString:futureString];
}

- (void)calendar:(FSCalendar *)calendar boundingRectWillChange:(CGRect)bounds animated:(BOOL)animated {
    // Do other updates here
    [self.view layoutIfNeeded];
}

- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillDefaultColorForDate:(NSDate *)date {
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
    
    if ([halfDatesArray containsObject:futureString]) {
        // Medio día: sin relleno, solo borde (ver borderDefaultColorForDate)
        return nil;
    } else if ([duplicateDatesArray containsObject:futureString]) {
        return [UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0];
    } else if ([datesArray containsObject:futureString]) {
        // retorna color verde se cambia por blanco o negro
        //return [UIColor colorNamed:@"Dia_seleccionado"];
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    } else {
        return nil;
    }
}

// Medio día: círculo solo con borde, verde o melón si hay empalme (igual que en el selector de fechas de Android)
- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance borderDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    [formatter setDateFormat:@"dd-MM-yyyy"];
    NSString *futureString = [formatter stringFromDate:date];
    if (![halfDatesArray containsObject:futureString]) {
        return nil;
    } else if ([duplicateDatesArray containsObject:futureString]) {
        return [UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0];
    } else {
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    }
}

- (void)calendar:(FSCalendar *)calendar willDisplayCell:(FSCalendarCell *)cell forDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    // Borde más visible para el medio día
    cell.shapeLayer.lineWidth = 2.0;
}

- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar {
   // //NSLog(@"CAMBIO MES");
    [self changeMonthName];
}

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
    
    if ([halfDatesArray containsObject:futureString]) {
        // Medio día sin relleno: texto normal
        return [UIColor colorNamed:@"Text_blanco"];
    } else if ([datesArray containsObject:futureString]) {
        return [UIColor colorNamed:@"Text_blanco_Inverted_R"];
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    if ([datesArray containsObject:futureString]) {
        MonthSelectCalendarViewController *navigation = [[MonthSelectCalendarViewController alloc]initWithNibName:@"MonthSelectCalendarViewController" bundle:[NSBundle mainBundle]];
        navigation.listItems = listItems;
        navigation.duplicateItems = duplicateDatesArray;
        navigation.dateSelected = date;
        navigation.datesAllItems = datesArray;
        navigation.allUserItems = allUsersData;
        navigation.monthStringActual = _monthToPassNumber;
        navigation.yearStringActual = _yearToPassNumber;
        [self.navigationController pushViewController:navigation animated:YES];
        return NO;
    } else {
        return NO;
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

@end

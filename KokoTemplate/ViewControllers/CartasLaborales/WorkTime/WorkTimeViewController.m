//
//  WorkTimeViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "WorkTimeViewController.h"
#import "HolidaysViewController.h"
#import "WorkTimeOptionsViewController.h"


@interface WorkTimeViewController () <PushNavigationDelegate> {
    NSMutableDictionary *optionsDataFood;
    NSMutableDictionary *optionsDataSection;
    NSMutableDictionary *optionsDataWorkTime;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UITextForm *businessDaysTextField;
@property (weak, nonatomic) IBOutlet UITextForm *checkInTimeTextField;
@property (weak, nonatomic) IBOutlet UITextForm *checkOutTimeTextField;
@property (weak, nonatomic) IBOutlet UITextForm *eatTimeTextField;
@property (weak, nonatomic) IBOutlet UITextForm *businessDaysEndTextField;

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *subTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoLabel;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *amToCheckInLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *amToCheckOutLeadingConstraint;

@property (weak, nonatomic) IBOutlet UIView *infoLabelView;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (weak, nonatomic) IBOutlet UIButton *checkInAmButton;
@property (weak, nonatomic) IBOutlet UIButton *checkInPmButton;
@property (weak, nonatomic) IBOutlet UIButton *checkOutAmButton;
@property (weak, nonatomic) IBOutlet UIButton *checkOutPmButton;

@property UITapGestureRecognizer *tapperDay;
@property UITapGestureRecognizer *tapperDayEnd;
@property UITapGestureRecognizer *tapperTimeIn;
@property UITapGestureRecognizer *tapperTimeOut;
@property UITapGestureRecognizer *tapperLaunchTime;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *diaFinalLeadingConstraint;

@property (strong, nonatomic) NSString *selectedCheckIn;
@property (strong, nonatomic) NSString *selectedCheckOut;

@property (nonatomic, assign) BOOL checkIn;
@property (nonatomic, assign) BOOL checkOut;

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation WorkTimeViewController
@synthesize delegate;
//VISTA Y METODOS DE HORARIO LABORAL PARA CARTAS LABORALES GUARDERIA

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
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
    optionsDataFood = [[NSMutableDictionary alloc] init];
    optionsDataSection = [[NSMutableDictionary alloc] init];
    optionsDataWorkTime = [[NSMutableDictionary alloc] init];
    _selectedCheckIn = [[NSString alloc] init];
    _selectedCheckOut = [[NSString alloc] init];
    _infoLabelView.layer.cornerRadius = 5;
    _nextButton.layer.cornerRadius = 20;
    
    if (IS_IPHONE_5) {
        _amToCheckInLeadingConstraint.constant = 40;
        _amToCheckOutLeadingConstraint.constant = 40;
        _diaFinalLeadingConstraint.constant = 58;
    }
    
    [self setStyles];
    [self setTappers];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

//ACCIONES DE BOTONES

- (IBAction)checkInAmAction:(id)sender {
    _selectedCheckIn = @"am";
    _checkIn = YES;
    if (_checkIn) {
        [_checkInAmButton setImage:[UIImage imageNamed: @"icnCircSeleccionado"] forState:UIControlStateNormal];
        [_checkInPmButton setImage:[UIImage imageNamed: @"icnCircNoseleccionado"] forState:UIControlStateNormal];
    }
}

- (IBAction)checkOutAmAction:(id)sender {
    _selectedCheckOut = @"am";
    _checkOut = YES;
    if (_checkOut) {
        [_checkOutAmButton setImage:[UIImage imageNamed: @"icnCircSeleccionado"] forState:UIControlStateNormal];
        [_checkOutPmButton setImage:[UIImage imageNamed: @"icnCircNoseleccionado"] forState:UIControlStateNormal];
    }
}

- (IBAction)checkInPmAction:(id)sender {
    _selectedCheckIn = @"pm";
    _checkIn = NO;
    if (!_checkIn) {
        [_checkInAmButton setImage:[UIImage imageNamed: @"icnCircNoseleccionado"] forState:UIControlStateNormal];
        [_checkInPmButton setImage:[UIImage imageNamed: @"icnCircSeleccionado"] forState:UIControlStateNormal];
    }
}

- (IBAction)checkOutPmAction:(id)sender {
    _selectedCheckOut = @"pm";
    _checkOut = NO;
    if (!_checkOut) {
        [_checkOutAmButton setImage:[UIImage imageNamed: @"icnCircNoseleccionado"] forState:UIControlStateNormal];
        [_checkOutPmButton setImage:[UIImage imageNamed: @"icnCircSeleccionado"] forState:UIControlStateNormal];
    }
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales detalle horario laboral"];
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

- (IBAction)nextAction:(id)sender {
    if ([self sendValidations]) {
        if ([self checkHours:[self dayNumbers:_businessDaysTextField.text] endDay:[self dayNumbers:_businessDaysEndTextField.text]]) {
            [optionsDataFood setObject:_eatTimeTextField.text forKey:@"hrs_comida"];
            [optionsDataWorkTime setObject:[NSString stringWithFormat:@"%@%@", _checkInTimeTextField.text,_selectedCheckIn] forKey:@"hra_entrada"];
            [optionsDataWorkTime setObject:[NSString stringWithFormat:@"%@%@", _checkOutTimeTextField.text,_selectedCheckOut] forKey:@"hra_salida"];
            [optionsDataSection setObject:_businessDaysEndTextField.text forKey:@"DiaFin"];
            [optionsDataSection setObject:_businessDaysTextField.text forKey:@"DiaInicio"];
            
            [delegate foodArray:optionsDataFood];
            [delegate timeArray:optionsDataWorkTime];
            [delegate sectionArray:optionsDataSection];
            [self.navigationController popViewControllerAnimated:YES];
            
        } else {
            [self alertHours];
        }
    }
}

-(void)setTappers {
    _tapperDay = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperDay setNumberOfTouchesRequired:1];
    _tapperDay.cancelsTouchesInView = NO;
    [_businessDaysTextField addGestureRecognizer:_tapperDay];
    
    _tapperDayEnd = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperDayEnd setNumberOfTouchesRequired:1];
    _tapperDayEnd.cancelsTouchesInView = NO;
    [_businessDaysEndTextField addGestureRecognizer:_tapperDayEnd];

    _tapperTimeIn = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperTimeIn setNumberOfTouchesRequired:1];
    _tapperTimeIn.cancelsTouchesInView = NO;
    [_checkInTimeTextField addGestureRecognizer:_tapperTimeIn];

    _tapperTimeOut = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperTimeOut setNumberOfTouchesRequired:1];
    _tapperTimeOut.cancelsTouchesInView = NO;
    [_checkOutTimeTextField addGestureRecognizer:_tapperTimeOut];

    _tapperLaunchTime = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperLaunchTime setNumberOfTouchesRequired:1];
    _tapperLaunchTime.cancelsTouchesInView = NO;
    [_eatTimeTextField addGestureRecognizer:_tapperLaunchTime];
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    UITextForm *textField = (UITextForm*)sender.view;
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
         [self openOptions:(int)textField.tag andMessage:[self getArray:(int)textField.tag]];
    }];
    [handle handleSingleTap:sender];
}

-(void)setStyles {
    _businessDaysTextField.tag = 1;
    _businessDaysEndTextField.tag = 2;
    _checkInTimeTextField.tag = 3;
    _checkOutTimeTextField.tag = 4;
    _eatTimeTextField.tag = 5;
    
    UIFont *font = _businessDaysTextField.font;
    //UIColor *textColors = [UIColor colorWithRed:95.0f / 255.0f green:96.0f / 255.0f blue:98.0f / 255.0f alpha:1.0f];
    _businessDaysTextField.font = [font fontWithSize:15];
    //[_businessDaysTextField setTextColor:textColors];
    
    _businessDaysEndTextField.font = [font fontWithSize:15];
   // [_businessDaysEndTextField setTextColor:textColors];
    
    _checkInTimeTextField.font = [font fontWithSize:15];
   // [_checkInTimeTextField setTextColor:textColors];
    
    _checkOutTimeTextField.font = [font fontWithSize:15];
   // [_checkOutTimeTextField setTextColor:textColors];
    
    _eatTimeTextField.font = [font fontWithSize:15];
   // [_eatTimeTextField setTextColor:textColors];
}

#pragma mark - Show Alert TextField

-(void) openOptions:(int)idType andMessage:(NSMutableArray*)arrayData {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = arrayData;
        alert.idType = idType;
        alert.delegate = self;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
      
        
   
         [self presentViewController:alert animated:YES completion:nil];
        
        //[self presentViewController:alert animated:YES completion:nil];
        
        
    
  
    });
}

-(NSMutableArray*)getArray:(int)idType {
    NSMutableArray *arrayOptions;
    if (idType == 1 || idType == 2) {
        NSMutableArray *arrayDays = [[NSMutableArray alloc]initWithObjects:@"Lunes",@"Martes", @"Miercoles",@"Jueves", @"Viernes", @"Sabado", @"Domingo", nil];
        arrayOptions = arrayDays;
    } else if (idType == 5) {
        arrayOptions = [[_workOptions valueForKey:@"horario_Comida"] valueForKey:@"hrs_comida"];
    } else {
        arrayOptions = [[_workOptions valueForKey:@"horario_Laboral"] valueForKey:@"hrs_laboral"];
    }
    return arrayOptions;
}

#pragma mark - WorkTimeOptionsViewControllerDelegate
-(void)getOption:(NSString *)option idType:(int)idType {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        if (idType == 1) {
            _businessDaysTextField.text = option;
        } else if (idType == 2) {
            _businessDaysEndTextField.text = option;
        } else if (idType == 3) {
            _checkInTimeTextField.text = option;
        } else if (idType == 4) {
            _checkOutTimeTextField.text = option;
        } else if (idType == 5) {
            _eatTimeTextField.text = option;
        }
    });
}

#pragma mark - Send Validation
-(BOOL) sendValidations{
    BOOL initialDay = [self validationText:_businessDaysTextField];
    BOOL endDay = [self validationText:_businessDaysEndTextField];
    BOOL checkIn = [self validationText:_checkInTimeTextField];
    BOOL checkOut = [self validationText:_checkOutTimeTextField];
    BOOL checkEatTime = [self validationText:_eatTimeTextField];
    
    if (!initialDay){
        return NO;
    }
    
    if (!endDay){
        return NO;
    }
    
    if (!checkIn){
        return NO;
    }
    
    if (!checkOut){
        return NO;
    }
    
    if (!checkEatTime){
        return NO;
    }
    
    if (![self validationAmPm]) {
        return NO;
    }

    return YES;
}

//VALIDACIÓN DE HORAS TRABAJADAS

-(BOOL)checkHours:(int)dayNumber endDay:(int)endDayNumber {
    NSMutableArray *dayArray = [[NSMutableArray alloc] init];
    [dayArray addObject:@(1)];
    [dayArray addObject:@(2)];
    [dayArray addObject:@(3)];
    [dayArray addObject:@(4)];
    [dayArray addObject:@(5)];
    [dayArray addObject:@(6)];
    [dayArray addObject:@(7)];
    NSArray *right;
    NSArray *left;
    NSInteger length = [dayArray count];
    int firstDayValue = 0;
    int secondDayValue = 0;
    if (endDayNumber == 7) {
        firstDayValue = [[dayArray objectAtIndex:dayNumber-1] intValue];
        secondDayValue = [[dayArray objectAtIndex:endDayNumber-1] intValue];
    } else {
        right = [dayArray subarrayWithRange:(NSRange){ .location = length - dayNumber, .length = dayNumber}];
        left = [dayArray subarrayWithRange:(NSRange){ .location = 0, .length = length - dayNumber}];
        right = [right arrayByAddingObjectsFromArray:left];
        
        if (dayNumber == 7) {
            NSMutableArray* reversedArray = [[NSMutableArray alloc] init];
            [reversedArray addObject:@(2)];
            [reversedArray addObject:@(3)];
            [reversedArray addObject:@(4)];
            [reversedArray addObject:@(5)];
            [reversedArray addObject:@(6)];
            [reversedArray addObject:@(7)];
            [reversedArray addObject:@(1)];
            firstDayValue = [[reversedArray objectAtIndex:dayNumber-1] intValue];
            secondDayValue = [[reversedArray objectAtIndex:endDayNumber-1] intValue];
        } else {
            firstDayValue = [[right objectAtIndex:dayNumber] intValue];
            secondDayValue = [[right objectAtIndex:endDayNumber] intValue];
        }
        
    }
   
    int daysDifference = 0;
    
    if (firstDayValue > secondDayValue) {
        daysDifference = firstDayValue;
    } else {
        daysDifference = secondDayValue;
    }
    
    if (daysDifference < 0 ) {
        daysDifference = daysDifference * -1;
    }
    
    
    NSString *timeIn = [NSString stringWithFormat:@"%@%@", _checkInTimeTextField.text,_selectedCheckIn];
    NSString *timeOut = [NSString stringWithFormat:@"%@%@", _checkOutTimeTextField.text,_selectedCheckOut];

    NSString *eatTimeHour = @"";
    NSString *eatTimeMinutes = @"";
    
    if ([_eatTimeTextField.text containsString:@"Horario"] || [_eatTimeTextField.text containsString:@"corrido"] || [_eatTimeTextField.text containsString:@""]) {
        eatTimeHour = @"0";
        eatTimeMinutes = @"0";
    } else {
        NSArray *componentsEatTime = [_eatTimeTextField.text componentsSeparatedByString:@":"];
        eatTimeHour = componentsEatTime[0];
        eatTimeMinutes = componentsEatTime[1];
        eatTimeMinutes = [eatTimeMinutes stringByReplacingOccurrencesOfString:@":" withString:@""];
    }
    
    
    float minutesEat;
    if ([eatTimeMinutes intValue] == 30) {
        minutesEat = 0.5;
    } else {
        minutesEat = 0;
    }
    float totalHours = daysDifference * ([self getDiffrenceHours:timeIn timeOut:timeOut] - ([eatTimeHour intValue] + minutesEat));
    if (totalHours > 48) {
        return NO;
    } else {
        return YES;
    }
}

-(int)dayNumbers:(NSString*)dayName {
    if ([dayName isEqualToString:@"Lunes"]) {
        return 1;
    } else if ([dayName isEqualToString:@"Martes"]) {
        return 2;
    } else if ([dayName isEqualToString:@"Miercoles"]) {
        return 3;
    } else if ([dayName isEqualToString:@"Jueves"]) {
        return 4;
    } else if ([dayName isEqualToString:@"Viernes"]) {
        return 5;
    } else if ([dayName isEqualToString:@"Sabado"]) {
        return 6;
    } else {
        return 7;
    }
}

-(float)getDiffrenceHours:(NSString*)timeIn timeOut:(NSString*)timeOut {
    
    NSArray *componentsIn = [timeIn componentsSeparatedByString:@":"];
    NSArray *componentsOut = [timeOut componentsSeparatedByString:@":"];
    
    NSString *hourIn = componentsIn[0];
    NSString *hourOut = componentsOut[0];
    
    NSString *minutsIn = componentsIn[1];
    minutsIn = [minutsIn stringByReplacingOccurrencesOfString:@":" withString:@""];
    minutsIn = [minutsIn stringByReplacingOccurrencesOfString:@"pm" withString:@""];
    minutsIn = [minutsIn stringByReplacingOccurrencesOfString:@"am" withString:@""];
    NSString *minutsOut = componentsOut[1];
    minutsOut = [minutsOut stringByReplacingOccurrencesOfString:@":" withString:@""];
    minutsOut = [minutsOut stringByReplacingOccurrencesOfString:@"pm" withString:@""];
    minutsOut = [minutsOut stringByReplacingOccurrencesOfString:@"am" withString:@""];
    
    if ([timeIn containsString:@"pm"]) {
        float changeTimeIn = [hourIn intValue];
        changeTimeIn = changeTimeIn + 12;
        hourIn = [NSString stringWithFormat:@"%f", changeTimeIn];
    }
    
    if ([timeOut containsString:@"pm"]) {
        float changeTimeOut = [hourOut intValue];
        changeTimeOut = changeTimeOut + 12;
        hourOut = [NSString stringWithFormat:@"%f", changeTimeOut];
    }
    
    float hoursTotal = [hourIn intValue] - [hourOut intValue];
    if (hoursTotal < 0 ) {
        hoursTotal = hoursTotal * -1;
    }
    
    float minutesTotal = [minutsIn intValue] - [minutsOut intValue];
    
    if (minutesTotal < 0 ) {
        minutesTotal = minutesTotal * -1;
    }
    
    if (minutesTotal == 60) {
        minutesTotal = 1;
    } else if (minutesTotal == 30) {
        minutesTotal = 0.5;
    }
    
    return hoursTotal - minutesTotal;
}

-(BOOL)validationText:(UITextForm*)text {
    if ([text.text isEqualToString:@""]) {
        [UIView animateWithDuration:1.0 animations:^{
         }];
        
        [Animations viewVibrateAnimationForItem:text];
        return NO;
    }
    return YES;
}

-(BOOL)validationAmPm {
    if ([_selectedCheckIn isEqualToString:@""]) {
        [UIView animateWithDuration:1.0 animations:^{
        }];
        [Animations viewVibrateAnimationForItem:_checkInAmButton];
        [Animations viewVibrateAnimationForItem:_checkInPmButton];
        return NO;
    } else if ([_selectedCheckOut isEqualToString:@""]) {
        [UIView animateWithDuration:1.0 animations:^{
        }];
        [Animations viewVibrateAnimationForItem:_checkOutAmButton];
        [Animations viewVibrateAnimationForItem:_checkOutPmButton];
        return NO;
    }
    return YES;
}

-(void)alertHours {
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert imageHidden];
    [alert buttonCancelHidden];
    [alert setOkButton:nil];
    alert.lblTitle.text = @"Atención";
    alert.lblMessage.text = @"La Jornada Laboral no debe ser mayor a 48 horas";
}

@end

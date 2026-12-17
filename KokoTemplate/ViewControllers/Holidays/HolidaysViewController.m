//
//  HolidaysViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "HolidaysViewController.h"
#import "CalenderModalViewController.h"
#import "LetterSendViewController.h"

@interface HolidaysViewController () <PushNavigationDelegate> {
    NSMutableDictionary *optionsHolidayDays;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UITextForm *dateOutTextField;
@property (weak, nonatomic) IBOutlet UITextForm *dateInTextField;

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *subtitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateInLabel;
@property (weak, nonatomic) IBOutlet UITextForm *dateOutLabel;
@property (strong, nonatomic) NSString *outDate;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (weak, nonatomic) IBOutlet UIImageView *dateInArrowImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation HolidaysViewController
@synthesize delegate;
//MODULO Y VISTA DE CARTAS LABORALES GUARDERIA VACACIONES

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
    _outDate = [[NSString alloc] init];
    _nextButton.layer.cornerRadius = 20;
    optionsHolidayDays = [[NSMutableDictionary alloc] init];
    UIFont *font = _dateOutTextField.font;
    UIColor *textColors = [Colors grayInvertedColor];
    _dateOutTextField.font = [font fontWithSize:15];
    [_dateOutTextField setTextColor:textColors];
    
    _dateInTextField.font = [font fontWithSize:15];
    [_dateInTextField setTextColor:textColors];
    
    _dateOutTextField.tag = 0;
    _dateInTextField.tag = 1;
    
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(openCalendar:)];
    tapper.cancelsTouchesInView = NO;
    [_dateInTextField addGestureRecognizer:tapper];
    
    UIGestureRecognizer *tapperSecond;
    tapperSecond = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(openCalendar:)];
    tapperSecond.cancelsTouchesInView = NO;
    [_dateOutTextField addGestureRecognizer:tapperSecond];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)nextAction:(id)sender {
    if ([self sendValidations]) {
        [self sendOptions];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales detalle vacaciones"];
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

//SE ABRE CALENDARIO

-(void)openCalendar:(UITapGestureRecognizer *) sender {
    
    CalenderModalViewController *calendarView = [[CalenderModalViewController alloc] initWithNibName:@"CalenderModalViewController" bundle:[NSBundle mainBundle]];
    calendarView.delegate = self;
    UITextForm *textField = (UITextForm*)sender.view;
    if ((int)textField.tag == 0) {
        _dateInTextField.text = @"";
    }
    [textField resignFirstResponder];
    calendarView.idDay = (int)textField.tag;
    if ((int)textField.tag == 1) {
        calendarView.inOutDay = _outDate;
    }
    calendarView.modalPresentationStyle = UIModalPresentationFullScreen;
    calendarView.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:calendarView animated:YES completion:nil];
}

-(void)getDays:(NSString *)option idDay:(int)idDay {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
    if (idDay == 0) {
        _dateOutTextField.text = option;
    } else {
        _dateInTextField.text = option;
    }
    });
}

-(void)getDays:(NSString *)option initialDate:(NSString *)initialDate idDay:(int)idDay {
    _dateOutTextField.text = option;
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        [_dateInTextField setAlpha:1.0];
        [_dateInLabel setAlpha:1.0];
        [_dateInArrowImage setAlpha: 1.0];
    });
    [_dateInTextField setUserInteractionEnabled:YES];
    _outDate = initialDate;
}

#pragma mark - Send Validation
-(BOOL) sendValidations{
    BOOL dayIn = [self validationText:_dateInTextField];
    BOOL dayOut = [self validationText:_dateOutTextField];
    
    if (!dayIn) {
        return NO;
    }
    
    if (!dayOut) {
        return NO;
    }
    
    return YES;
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

-(void)sendOptions {
//    [_options removeObjectForKey:@"sello"];
//    if (seal) {
//        [_options setObject:@"1" forKey:@"sello"];
//    } else {
//        [_options setObject:@"0" forKey:@"sello"];
//    }
    [optionsHolidayDays setObject:_dateOutTextField.text forKey:@"FechaIni"];
    [optionsHolidayDays setObject:_dateInTextField.text forKey:@"FechaFin"];
//    LetterSendViewController *letterSendNavigation = [[LetterSendViewController alloc]initWithNibName:@"LetterSendViewController" bundle:[NSBundle mainBundle]];
//    letterSendNavigation.options = _options;
//    letterSendNavigation.optionsDataFood = _optionsDataFood;
//    letterSendNavigation.optionsDataWorkTime = _optionsDataWorkTime;
//    letterSendNavigation.optionsDataSection = _optionsDataSection;
//    letterSendNavigation.optionsHolydayDays = optionsHolidayDays;
//    letterSendNavigation.letterType = _letterType;
//    letterSendNavigation.kinderOptions = _kinderOptions;
//    letterSendNavigation.letterName = _letterName;
//    [self.navigationController pushViewController:letterSendNavigation animated:YES];
    
    [delegate holidaysArray:optionsHolidayDays];
    [self.navigationController popViewControllerAnimated:YES];
}

@end

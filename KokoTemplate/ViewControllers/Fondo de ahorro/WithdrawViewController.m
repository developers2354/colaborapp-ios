//
//  WithdrawViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/7/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WithdrawViewController.h"
#import "LoansSavingFoundFacade.h"
#import "RetiroVO.h"
#import "TicketAlertViewController.h"



@interface WithdrawViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (strong, nonatomic) IBOutlet UIView *codeView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIScrollView *withdrawScroll;
@property (weak, nonatomic) IBOutlet UIButton *withDrawButton;
@property (strong, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *savingsView;
@property (strong, nonatomic) IBOutlet UIView *mainView;

@property (weak, nonatomic) IBOutlet UILabel *margenTopAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalSavingsTopAmmountLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *margenTopLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *additionalSavingsTrailingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *margenAmmountLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *additionalSavingsAmmountTrailingConstraint;

@property (weak, nonatomic) IBOutlet UILabel *wcalbl;
@property (weak, nonatomic) IBOutlet UILabel *withdrawTitleLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *withdrawTitleHeight;
@property (weak, nonatomic) IBOutlet UILabel *changeWithdrawTitle;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *changeWithdrawHeight;
@property (weak, nonatomic) IBOutlet UILabel *processWithdrawAmmountLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processWithdrawAmmounHeight;
@property (weak, nonatomic) IBOutlet UITextField *wCAT;
@property (weak, nonatomic) IBOutlet UILabel *withdrawWarningMessage;

@property (weak, nonatomic) IBOutlet UILabel *savingsAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *savingsTitleLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *savingsTitleHeight;
@property (weak, nonatomic) IBOutlet UILabel *changeSavingsTitle;
@property (weak, nonatomic) IBOutlet UILabel *processSavingLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processSavingHeight;
@property (weak, nonatomic) IBOutlet UITextField *savingsTextField;

@property (nonatomic) BOOL normalViewOn;
@property (nonatomic) BOOL fromButtonAction;
@property (weak, nonatomic) IBOutlet UILabel *totalLabel;
@property (strong, nonatomic) NSNumber *savinsTotal;
@property (strong, nonatomic) NSNumber *withdrawTotal;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;

@property (weak, nonatomic) IBOutlet UILabel *disponibleEnMargenLabel;
@property (weak, nonatomic) IBOutlet UILabel *disponibleEnAhorroLabel;
@property (nonatomic) BOOL onlineWithdrawOn;
@property (weak, nonatomic) IBOutlet UIView *withdrawMainView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *withdrawNewMessageHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topLabelChangeToTextFieldConstraint;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;


@end

@implementation WithdrawViewController

//METODOS PARA FLUJO DE RETIRO

- (void)viewDidLoad { 
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    [self setSecurity];
    action = [[DeskChatViewController alloc]init];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer sendVisits:@"9" access:@"1"];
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
    // Do any additional setup after loading the view from its nib.
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    [self normalView];
    _margenTopAmmountLabel.text = _margenString;
    _wcalbl.text = _margenString;
    _additionalSavingsTopAmmountLabel.text = _ahorroString;
    _savingsAmmountLabel.text = _ahorroString;
    _wCAT.tag = 0;
    
    _savingsTextField.tag = 1;
    _savinsTotal = [[NSNumber alloc] init];
    _withdrawTotal = [[NSNumber alloc] init];
    _savingsTextField.delegate = self;
    _wCAT.delegate = self;
    if (IS_IPHONE_5) {
        _margenTopLeadingConstraint.constant = 43;
        _additionalSavingsTrailingConstraint.constant = 43;
        _margenAmmountLeadingConstraint.constant = 41;
        _additionalSavingsAmmountTrailingConstraint.constant = 41;
        UIFont *font = _disponibleEnMargenLabel.font;
        _disponibleEnMargenLabel.font = [font fontWithSize:10];
        _disponibleEnAhorroLabel.font = [font fontWithSize:10];
    }
    _onlineWithdrawOn = NO;
    [self connected];
    
}
#pragma - Security hiddens
// movido por seguridad mps
-(void)setSecurity{
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                    selector:@selector(didEnterBackground:)
                            name:UIApplicationDidEnterBackgroundNotification
                            object:nil];

        [[NSNotificationCenter defaultCenter] addObserver:self
    selector:@selector(didBecomeActive:)
    name:UIApplicationDidBecomeActiveNotification
    object:nil];
    
    self.wCAT.autocorrectionType = UITextAutocorrectionTypeNo;
    //self.withdrawCreditAmountTextfield.secureTextEntry = YES;
}

-(void)didEnterBackground:(NSNotification *)notification
{
    [self withdrawCreditAmountTextfield:YES];
}

-(void)didBecomeActive:(NSNotification *)notification
{
    [self withdrawCreditAmountTextfield:NO];
}

-(void)withdrawCreditAmountTextfield:(BOOL)hidden
{
    NSLog(@"Hidden");

    self.wCAT.hidden = hidden;
}

#pragma - Layoud
-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self registerForKeyboardNotifications];
    [_withdrawScroll addSubview:_contentView];
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height)];
    if (_normalViewOn == YES) {
        [_withdrawScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    } else {
        [_withdrawScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    }
    
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _savingsView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.11f].CGColor;
    _savingsView.layer.shadowOffset = CGSizeMake(3, 4);
    _savingsView.layer.shadowOpacity = 1;
    _savingsView.layer.shadowRadius = 10;
    
    _withDrawButton.layer.cornerRadius = 5;
    
    _withdrawMainView.layer.cornerRadius = 6;
  //  _withdrawMainView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _withdrawMainView.layer.shadowOffset = CGSizeMake(1, 2);
    _withdrawMainView.layer.shadowOpacity = 1;
    _withdrawMainView.layer.shadowRadius = 6;
}

#pragma - Views
-(void)normalView {
    _normalViewOn = YES;
    _withdrawTitleHeight.constant = 0;
    _processWithdrawAmmounHeight.constant = 0;
    _savingsTitleHeight.constant = 0;
    _processSavingHeight.constant = 0;
}

-(void)processView {
    _normalViewOn = NO;
    _withdrawTitleHeight.constant = 18;
    _processWithdrawAmmounHeight.constant = 38;
    _savingsTitleHeight.constant = 18;
    _processSavingHeight.constant = 38;
}

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_withDrawButton setHidden:YES];
    [_withDrawButton setUserInteractionEnabled:NO];
    [_withdrawScroll setHidden:YES];
    [_withdrawScroll setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_withDrawButton setHidden:NO];
    [_withdrawScroll setHidden:NO];
    [_withdrawScroll setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
}


#pragma IBActions

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)withdrawAction:(id)sender {
     
    
    [_withDrawButton setUserInteractionEnabled:NO];
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        _fromButtonAction = YES;
        NSString *credit = _wCAT.text;
        NSString *savings = _savingsTextField.text;
        if ([credit isEqualToString:@""]) {
            credit = _processWithdrawAmmountLabel.text;
            if ([credit isEqualToString:@""]) {
                credit = @"0";
            }
        }
        
        if ([savings isEqualToString:@""]) {
            savings = _processSavingLabel.text;
            if ([savings isEqualToString:@""]) {
                savings = @"$0";
            }
        }
        
        NSString *withdrawString = credit;
        NSString *savingsString = savings;
        
        withdrawString = [withdrawString stringByReplacingOccurrencesOfString:@"," withString:@""];
        withdrawString = [withdrawString stringByReplacingOccurrencesOfString:@"$" withString:@""];
        float withdrawValue = [withdrawString floatValue];
        
        savingsString = [savingsString stringByReplacingOccurrencesOfString:@"," withString:@""];
        savingsString = [savingsString stringByReplacingOccurrencesOfString:@"$" withString:@""];
        float savingsValue = [savingsString floatValue];
        
        NSString *margenNewString = _margenString;
        margenNewString = [margenNewString stringByReplacingOccurrencesOfString:@"," withString:@""];
        margenNewString = [margenNewString stringByReplacingOccurrencesOfString:@"$" withString:@""];
        float margenValue = [margenNewString floatValue];
        if (margenValue < 0) {
            margenValue = 0;
        }
        
        NSString *savingsNewString = _ahorroString;
        savingsNewString = [savingsNewString stringByReplacingOccurrencesOfString:@"," withString:@""];
        savingsNewString = [savingsNewString stringByReplacingOccurrencesOfString:@"$" withString:@""];
        float savingsOldValue = [savingsNewString floatValue];
        if (savingsOldValue < 0) {
            savingsOldValue = 0;
        }
        
        if ((withdrawValue > margenValue) && ([_processWithdrawAmmountLabel.text isEqualToString:@""])) {
            [hud dismiss];
            [self showErrorlAlert:@"No cuenta con saldo disponible" setAcceptBlock:^{[_withDrawButton setUserInteractionEnabled:YES];} andSetCancel:nil];
        } else {
            if ((savingsValue > savingsOldValue) && ([_processSavingLabel.text isEqualToString:@""])) {
                [hud dismiss];
                [self showErrorlAlert:@"No cuenta con saldo disponible" setAcceptBlock:^{[_withDrawButton setUserInteractionEnabled:YES];} andSetCancel:nil];
            } else {
                [self startService:@"3" margen:credit ahorro:savings];
                [_withDrawButton setUserInteractionEnabled:YES];
            }
        }
    } else {
        [self showErrorView];
        [_withDrawButton setUserInteractionEnabled:YES];
    }
}

- (IBAction)reloadAction:(id)sender {
    [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro retiro"];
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

#pragma mark - Texfield delegate
//DELEGADOS DE TEXTVIEW

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    if (!textField.inputAccessoryView) {
        textField.inputAccessoryView = [self keyboardToolBar];
    }
}

-(void)textFieldDidEndEditing:(UITextField *)textField {
    double withdrawT;
    double savingsT;
    if ([textField.text isEqualToString:@""]) {
        if (textField.tag == 0) {
            _withdrawTotal = 0;
        } else {
            _savinsTotal = 0;
        }
    } else if ([textField.text containsString:@"."]) {
        NSArray *strings = [textField.text componentsSeparatedByString:@"."];
        NSString *checkString = strings[1];
        if ([checkString length] == 1) {
            NSString *value =textField.text;
            textField.text = [NSString stringWithFormat:@"%@0", value];
        } else if ([checkString length] == 0) {
            textField.text = [NSString stringWithFormat:@"%@00", textField.text];
        }
    } else {
        NSString *value =textField.text;
        textField.text = [NSString stringWithFormat:@"%@.00", value];
    }
    
    withdrawT = [_withdrawTotal doubleValue];
    savingsT = [_savinsTotal doubleValue];
    withdrawT = withdrawT + savingsT;
    _totalLabel.text = [NSString stringWithFormat:@"TOTAL IMPORTE: $%@", [self formatValue:withdrawT]];
    
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        }
    }
    
    if ([string isEqualToString:@"."] && [textField.text isEqualToString:@""]) {
        textField.text = @"$0.";
        return NO;
    }
    
    if ([textField.text containsString:@"."]) {
        NSArray *strings = [textField.text componentsSeparatedByString:@"."];
        NSString *checkString = strings[1];
        if ([checkString length] >= 2 && ![string isEqualToString:@""]) {
            return NO;
        }
    }
    
    
    if (textField.text.length > 14 && range.length!=1 && string.length!=0) {
    } else {
        if ((range.length == textField.text.length) & (string.length == 0)) {
            textField.text = @"";
            return  NO;;
        } else if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
            return YES;
        }
        
        if (range.length==1 && string.length==0 && (textField.text.length == 2)) {
            textField.text = @"";
//            if (textField.tag == 0) {
//                _withdrawTotal = 0;
//            } else {
//                _savinsTotal = 0;
//            }
            return NO;
        }
        
        // First check whether the replacement string's numeric...
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
        bool isNumeric = [string isEqualToString:filtered];
        
        // Then if the replacement string's numeric, or if it's
        // a backspace, or if it's a decimal point and the text
        // field doesn't already contain a decimal point,
        // reformat the new complete number using
        // NSNumberFormatterDecimalStyle
        if (isNumeric ||
            [string isEqualToString:@""] ||
            ([string isEqualToString:@"."] &&
             [textField.text rangeOfString:@"."].location == NSNotFound)) {
                
                // Create the decimal style formatter
                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
                [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
                [formatter setMaximumFractionDigits:10];
                
                // Combine the new text with the old; then remove any
                // commas from the textField before formatting
                NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
                NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
                numberWithoutCommas = [numberWithoutCommas stringByReplacingOccurrencesOfString:@"$" withString:@""];
                NSNumber *number = [formatter numberFromString:numberWithoutCommas];
                
                if (textField.tag == 0) {
                    _withdrawTotal = number;
                } else {
                    _savinsTotal = number;
                }
                
                NSString *formattedString = [formatter stringFromNumber:number];
                
                // If the last entry was a decimal or a zero after a decimal,
                // re-add it here because the formatter will naturally remove
                // it.
                if ([string isEqualToString:@"."] &&
                    range.location == textField.text.length) {
                    formattedString = [formattedString stringByAppendingString:@"."];
                }
                
                textField.text = [NSString stringWithFormat:@"$%@", formattedString];
            }
        
        // Return no, because either the replacement string is not
        // valid or it is and the textfield has already been updated
        // accordingly
        return NO;
    }
    return NO;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    double withdrawT = [_withdrawTotal doubleValue];
    double savingsT = [_savinsTotal doubleValue];
    withdrawT = withdrawT + savingsT;
    _totalLabel.text = [NSString stringWithFormat:@"TOTAL IMPORTE: $%@", [self formatValue:withdrawT]];
    [textField resignFirstResponder];
    return NO;
}

- (NSString*)formatValue:(double)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    [formatter setMinimumFractionDigits:2];
    NSString *totalValue = [NSString stringWithFormat:@"%.02f", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
    return [formatter stringFromNumber:number];
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [[UIMenuController sharedMenuController] setMenuVisible:NO animated:NO];
    }];
    return [super canPerformAction:action withSender:sender];
}


#pragma mark - Show Alert

-(void) showPrintsAlert:(NSString*)title message:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertViewController *alertPrint = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint setCancelBlock:cancel];
        alertPrint.newStyle = YES;
        alertPrint.lblTitle.text = title;
        alertPrint.lblMessage.text = message;
        UIFont *font = alertPrint.lblMessage.font;
        if (IS_IPHONE_5) {
            alertPrint.lblMessage.font = [font fontWithSize:13];
        } else {
            alertPrint.lblMessage.font = [font fontWithSize:15];
        }
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint buttonCancelHidden];
        [alertPrint imageHidden];
        [hud dismiss];
    });
}

-(void) showNormalAlert:(NSString*)message folio:(NSString*)folio date:(NSString*)date time:(NSString*)time setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertWithdrawSavingsViewController *alert = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        [alert setAcceptBlock:accept];
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
        alert.messageLabel.text = message;
        alert.folioLabel.text = folio;
        alert.dateLabel.text = date;
        alert.timeLabel.text = time;
        [hud dismiss];
    });
}

-(void) showErrorlAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        alert.newStyle = YES;
        [alert setAcceptBlock:accept];
        [alert setCancelBlock:cancel];
        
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
        if (message.length > 103) {
            alert.lblMessageHeightCheck.constant = 75;
            alert.alertViewHeight.constant = 280;
        }
        [alert.alertImage setImage:[UIImage imageNamed: @"icnError"]];
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil ];
//        [hud dismiss];
    });
}


-(void) ticketAlert:(NSString*)mainMessage fCT:(NSString*)fCT fC:(NSString*)fC fST:(NSString*)fST folioSavings:(NSString*)folioSavings setAcceptBlock:(void(^)(void))accept {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        TicketAlertViewController *alert = [[TicketAlertViewController alloc] initWithNibName:@"TicketAlertViewController" bundle:[NSBundle mainBundle]];
        //[alert restartView];
        [alert setAcceptBlock:accept];
        alert.mainTitleLabel.text = mainMessage;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        if ([fST isEqualToString:@""] && ![fCT isEqualToString:@""]) {
            alert.cFLabel.text = fCT;
            alert.cfvlbl.text = fC;
        } else if ([fCT isEqualToString:@""] && ![fST isEqualToString:@""]) {
            alert.cFLabel.text = fST;
            alert.cfvlbl.text = folioSavings;
        } else {
            [alert.savingsFolioLabel setHidden:NO];
            [alert.savingsFolioValueLabel setHidden:NO];
            alert.cFLabel.text = fCT;
            alert.cfvlbl.text = fC;
            alert.savingsFolioLabel.text = fST;
            alert.savingsFolioValueLabel.text = folioSavings;
        }
    });
}

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
//        [self conexionViewSuccess];
        [self startService:@"2" margen:nil ahorro:nil];
    } else {
        [self showErrorView];
    }
}


//LLAMADO DE SERVICIO
-(void)startService:(NSString *)option margen:(NSString*)margenAmmount ahorro:(NSString*)ahorroAmount {
    //NSLog(@"%@", [NSString stringWithFormat:@"Retiro: %@-%@-%@",option, margenAmmount, ahorroAmount]);
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade withdrawConsult:idUser service:option  margenCredito:margenAmmount ahorroAdicional:ahorroAmount  successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                
                 if ([errorCode isEqualToString:@"-6"]) {
                     LogOutHelper *navigation = [[LogOutHelper alloc] init];
                     [navigation logOutNavigation:self.navigationController];
                }else{
                    UserVO *user = [SimplePersistance GetUserInfo];
                    if(user.beneficiosDesdeMenu) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation backNavigationForMenu:self.navigationController];
                    }else{
                        [self.navigationController popViewControllerAnimated:YES];
                    }
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            RetiroVO *withdraw = [[RetiroVO alloc] init];
            withdraw = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[RetiroVO class]];
            if (_fromButtonAction !=YES ) {
                if (withdraw.opc_retiroenlinea == 1) {
                    _onlineWithdrawOn = YES;
                }
                NSNumber *checkSavings = [NSNumber numberWithFloat:withdraw.imp_ahorroadicional];
                NSNumber *checkCredit = [NSNumber numberWithFloat:withdraw.imp_margencredito];
                
                if ([checkSavings intValue] == 0) {
                    checkSavings = nil;
                }
                
                if ([checkCredit intValue] == 0) {
                    checkCredit = nil;
                }
                
                if (![withdraw.des_bloqueoAhorro isEqualToString:@""] && !(withdraw.des_bloqueoAhorro == nil)) {
                    _withdrawWarningMessage.text = withdraw.des_bloqueoAhorro;
                    _withdrawWarningMessage.textColor = [Utils colorWithHexString:withdraw.des_colorletra];
                    _withdrawNewMessageHeight.constant = 47;
                    _topLabelChangeToTextFieldConstraint.constant = 4;
                    [_savingsTextField setUserInteractionEnabled:NO];
                }
                
                if ([withdraw.des_cambiar isEqualToString:@""] && ((checkSavings == nil && checkCredit == nil))) {
                    _changeWithdrawTitle.text = @"Quiero disponer";
                    _changeSavingsTitle.text = @"Quiero disponer";
                    _savingsTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa una cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                               ];
                    _wCAT.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa una cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                                            ];
                } else {
                    _changeWithdrawTitle.text = withdraw.des_cambiar;
                    _changeSavingsTitle.text = withdraw.des_cambiar;
                    _processSavingLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:withdraw.imp_ahorroadicional]];
                    _processWithdrawAmmountLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:withdraw.imp_margencredito]];
                    _savingsTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa otra cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                               ];
                    _wCAT.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa otra cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                                            ];
                    [self processView];
                    [self.view setNeedsDisplay];
                }
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                    
                    if (withdraw.opc_filiales == 1) {
                        [self showPrintsAlert:@"Atención" message:withdraw.des_mensaje setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
                    } else {
                        if (![withdraw.des_mensaje isEqualToString:@""]) {
                            [self showPrintsAlert:@"Atención" message:withdraw.des_mensaje setAcceptBlock:nil andSetCancel:nil];
                        }
                    }
                });
            } else {
                [hud dismiss];
                if (withdraw.clv_clave == 1) {
                    if (_onlineWithdrawOn == YES) {
                        [self ticketAlert:withdraw.des_mensaje fCT:withdraw.formapago fC:withdraw.clv_folio fST:withdraw.formapagoahorro folioSavings:withdraw.clv_folioahorro setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];}];
                    } else {
                        [self showNormalAlert:withdraw.des_mensaje folio:[NSString stringWithFormat:@"Folio: %@", withdraw.clv_folio] date:[NSString stringWithFormat:@"Fecha: %@",withdraw.fec_captura] time:[NSString stringWithFormat:@"Hora: %@",withdraw.hrs_captura] setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
                    }
                } else {
                    [self showErrorlAlert:withdraw.des_mensaje setAcceptBlock:nil andSetCancel:nil];
                }
            }
            
            [self hideErrorView];
        }
    } errorBlock:^(id error) {
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:nil andSetCancel:nil];
        [hud dismiss];
    }];
}

- (void)registerForKeyboardNotifications {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWasShown:)
                                                 name:UIKeyboardDidShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillBeHidden:)
                                                 name:UIKeyboardWillHideNotification object:nil];
}

- (void)keyboardWasShown:(NSNotification*)aNotification {
    NSDictionary* info = [aNotification userInfo];
    CGSize kbSize = [[info objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    UIEdgeInsets contentInsets = UIEdgeInsetsMake(0.0, 0.0, kbSize.height + 15, 0.0);
    self.withdrawScroll.contentInset = contentInsets;
    self.withdrawScroll.scrollIndicatorInsets = contentInsets;
    
    // If active text field is hidden by keyboard, scroll it so it's visible
    // Your application might not need or want this behavior.
    CGRect aRect = self.view.frame;
    aRect.size.height -= kbSize.height;
    /*if (!CGRectContainsPoint(aRect, activeField.frame.origin) ) {
     CGPoint scrollPoint = CGPointMake(0.0, activeField.frame.origin.y-kbSize.height);
     [ self.scrollView setContentOffset:scrollPoint animated:YES];
     }*/
}

-(void)doneToolbar {
    [self resignFirstResponder];
    [self.view endEditing:YES];
}

- (UIToolbar *)keyboardToolBar {
    UIToolbar* numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, 50)];
    numberToolbar.items = [NSArray arrayWithObjects:
                           [[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil],
                           [[UIBarButtonItem alloc]initWithTitle:@"Done" style:UIBarButtonItemStyleDone target:self action:@selector(doneToolbar)],
                           nil];
    [numberToolbar sizeToFit];
    return numberToolbar;
}

// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification {
    UIEdgeInsets contentInsets = UIEdgeInsetsZero;
    self.withdrawScroll.contentInset = contentInsets;
    self.withdrawScroll.scrollIndicatorInsets = contentInsets;
    
    if ([_wCAT.text isEqualToString:@""]) {
        if ([_savingsTextField.text isEqualToString:@""]) {
            [_withDrawButton setUserInteractionEnabled:NO];
            [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Text Inactive"]];
//            [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
        } else {
            [_withDrawButton setUserInteractionEnabled:YES];
            [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
//            [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
        }
    } else {
        [_withDrawButton setUserInteractionEnabled:YES];
        [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
//        [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
    }
    
    if ([_savingsTextField.text isEqualToString:@""]) {
        if ([_wCAT.text isEqualToString:@""]) {
            [_withDrawButton setUserInteractionEnabled:NO];
            
            [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Text Inactive"]];
          //  [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
        } else {
            [_withDrawButton setUserInteractionEnabled:YES];
            [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
//            [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
        }
    } else {
        [_withDrawButton setUserInteractionEnabled:YES];
        [_withDrawButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
//        [_withDrawButton setTitleColor:[UIColor colorWithRed:255 green:255 blue:255 alpha:1] forState:UIControlStateNormal];
    }
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (IBAction)btnCancelarOtp:(id)sender {
    
    [UIView animateWithDuration:0.5 animations:^{
        // Fade out la primera subvista
        self.mainView.alpha = 0.4;
        
        // Fade in la segunda subvista
        self.mainView.alpha = 1.0;
    }];
    self.view = self.mainView;
}
@end

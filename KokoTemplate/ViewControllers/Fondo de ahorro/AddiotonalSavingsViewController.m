//
//  AddiotonalSavingsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/13/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AddiotonalSavingsViewController.h"
#import "SavingsVO.h"
#import "LoansSavingFoundFacade.h"
#import "AlertSavingsViewController.h"

@interface AddiotonalSavingsViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *addButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *savingsView;

@property (weak, nonatomic) IBOutlet UILabel *ahorroTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *cuotaAhorroLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalSavingsLabel;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UILabel *actualAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *processLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processAmmountHeightLabel;
@property (weak, nonatomic) IBOutlet UILabel *processAmmountLabel;
@property (weak, nonatomic) IBOutlet UITextField *ammountTextField;
@property (nonatomic) BOOL normalViewOn;
@property (nonatomic) BOOL alertMax;
@property (weak, nonatomic) IBOutlet UILabel *ahorroCambioLabel;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;
@property (nonatomic, assign) int maxRetiro;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation AddiotonalSavingsViewController

//AHORRO ADICIONAL MODULO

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
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer sendVisits:@"9" access:@"3"];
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
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _additionalSavingsLabel.text = _ahorroString;
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    UIFont *font = _processLabel.font;
    if (IS_IPHONE_5) {
        _cuotaAhorroLabel.font = [font fontWithSize:10];
    }
    [self connected];
    _ammountTextField.delegate = self;
    // Do any additional setup after loading the view from its nib.
    [_addButton setUserInteractionEnabled:NO];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self registerForKeyboardNotifications];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _savingsView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.11f].CGColor;
    _savingsView.layer.shadowOffset = CGSizeMake(3, 4);
    _savingsView.layer.shadowOpacity = 1;
    _savingsView.layer.shadowRadius = 10;
    
    _addButton.layer.cornerRadius = 5;
    _contentView.layer.cornerRadius = 5;
    
}

- (void)viewWillAppear:(BOOL)animated {
    if (IS_IPHONE_5) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    if (IS_IPHONE_5) {
        [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    }
}

#pragma mark - IBActions
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)addAction:(id)sender {
    [_addButton setUserInteractionEnabled:NO];
    NSString *workersPay = _ammountTextField.text;
    workersPay = [workersPay stringByReplacingOccurrencesOfString:@"," withString:@""];
    workersPay = [workersPay stringByReplacingOccurrencesOfString:@"$" withString:@""];
    int inputValue = [workersPay intValue];
    
    if (inputValue > _maxRetiro) {
        _alertMax = YES;
        [self showSavingsAlert:[NSString stringWithFormat:@"$%d", _maxRetiro] setAcceptBlock:nil andSetCancel:nil];
        [_addButton setUserInteractionEnabled:YES];
    } else {
        [self showSavingsAlert:_ammountTextField.text setAcceptBlock:^{[self startService:@"8" ahorro:_ammountTextField.text];} andSetCancel:nil];
    }
    
}

- (IBAction)reloadAction:(id)sender {
    [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro adicional"];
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

#pragma mark - Show Alert

-(void) showSavingsAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertSavingsViewController *alertPrint = [[AlertSavingsViewController alloc] initWithNibName:@"AlertSavingsViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint savingsView];
        if (_alertMax == YES) {
            alertPrint.descriptionLabel.text = @"Tú máxima cuota de ahorro a capturar es de:";
            _alertMax = NO;
            [alertPrint.okButton setHidden:YES];
            [alertPrint.okButton setUserInteractionEnabled:NO];
            [alertPrint.cancelButton setHidden:YES];
            [alertPrint.cancelButton setUserInteractionEnabled:NO];
            [alertPrint.okAdditionalButton setHidden:NO];
            [alertPrint.okAdditionalButton setUserInteractionEnabled:YES];
            alertPrint.descriptionHeight.constant = 60;
        } else {
            alertPrint.descriptionLabel.text = @"Tú nueva cuota es de:";
            [alertPrint.okButton setHidden:NO];
            [alertPrint.okButton setUserInteractionEnabled:YES];
            [alertPrint.cancelButton setHidden:NO];
            [alertPrint.cancelButton setUserInteractionEnabled:YES];
        }
        alertPrint.ammountabel.text = message;
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [_addButton setUserInteractionEnabled:YES];
        [hud dismiss];
    });
}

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
        alertPrint.lblMessage.font = [font fontWithSize:15];
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint buttonCancelHidden];
        [alertPrint imageHidden];
        [hud dismiss];
    });
}

-(void) showNormalAlert:(NSString*)messageOne subtitle:(NSString*)sub ammount:(NSString*)ammount setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertWithdrawSavingsViewController *alert = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        [alert setAcceptBlock:accept];
        alert.dateLabelHeight.constant = 0;
        alert.timeLabelHeight.constant = 33;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
        alert.messageLabel.text = messageOne;
        alert.folioLabel.text = sub;
        UIFont *font = alert.timeLabel.font;
        alert.timeLabel.font =  [font fontWithSize:26];
        alert.timeLabel.text = ammount;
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

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService:@"7" ahorro:nil];
    } else {
        [self showErrorView];
    }
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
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
}


// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification {
    if ([_ammountTextField.text isEqualToString:@""]) {
        [_addButton setUserInteractionEnabled:NO];
        [_addButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    } else {
        [_addButton setUserInteractionEnabled:YES];
        [_addButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
    }
    
}

#pragma mark - Texfield delegate

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    if (!textField.inputAccessoryView) {
        textField.inputAccessoryView = [self keyboardToolBar];
    }
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        }
    }
    if (textField.text.length > 11 && range.length!=1 && string.length!=0) {
    } else {
        if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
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
                
//                if (textField.tag == 0) {
//                    _withdrawTotal = number;
//                } else {
//                    _savinsTotal = number;
//                }
                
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

- (NSString*)formatValue:(int)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:10];
    NSString *totalValue = [NSString stringWithFormat:@"%d", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [[UIMenuController sharedMenuController] setMenuVisible:NO animated:NO];
    }];
    return [super canPerformAction:action withSender:sender];
}


#pragma - Views
-(void)normalView {
    _normalViewOn = YES;
    _processLabelHeight.constant = 0;
    _processAmmountHeightLabel.constant = 0;
}

-(void)processView {
    _normalViewOn = NO;
    _processAmmountHeightLabel.constant = 38;
    _processLabelHeight.constant = 18;
}

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_addButton setHidden:YES];
    [_addButton setUserInteractionEnabled:NO];
    [_contentView setHidden:YES];
    [_contentView setUserInteractionEnabled:NO];
    [_savingsView setHidden:YES];
    [_savingsView setUserInteractionEnabled:NO];
    [_ahorroTitleLabel setHidden:YES];
    [_ahorroTitleLabel setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_addButton setHidden:NO];
    [_contentView setHidden:NO];
    [_contentView setUserInteractionEnabled:YES];
    [_savingsView setHidden:NO];
    [_savingsView setUserInteractionEnabled:YES];
    [_ahorroTitleLabel setHidden:NO];
    [_ahorroTitleLabel setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
}

//LLAMADO AL SERVICIO

-(void)startService:(NSString *)option ahorro:(NSString*)ahorroAmount {
    [_addButton setUserInteractionEnabled:NO];
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade savingsConsultAndSave:idUser option:option ahorroAdicional:ahorroAmount successBlock:^(id data) {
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
            SavingsVO *savings = [[SavingsVO alloc] init];
            savings = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[SavingsVO class]];
            NSString *message = savings.des_mensaje;
            if (message == nil) {
                int savingsAmmount = savings.imp_cuotaproceso;
                _maxRetiro = savings.imp_maximo;
                if (savingsAmmount == 0) {
                    [self normalView];
                    _ammountTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa una cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                               ];
                    _actualAmmountLabel.text = [NSString stringWithFormat:@"$%d", savings.imp_cuotaahorro];
                } else {
                    [self processView];
                    _ammountTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa otra cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                                               ];
                    [_addButton setTitle:@"Cambiar" forState:UIControlStateNormal];
                    
                    _ahorroTitleLabel.text = savings.des_titulo;
                    _cuotaAhorroLabel.text = savings.des_actual;
                    _actualAmmountLabel.text = [NSString stringWithFormat:@"$%d", savings.imp_cuotaahorro];
                    _processLabel.text = savings.des_proceso;
                    _ahorroCambioLabel.text = savings.des_ahorro;
                    _processAmmountLabel.text = [NSString stringWithFormat:@"$%d", savings.imp_cuotaproceso];
                }
            } else {
                NSArray *itemAmmount = [savings.des_mensaje componentsSeparatedByString:@"$"];
                NSArray *items = [savings.des_mensaje componentsSeparatedByString:@". "];
                NSString *title = [NSString stringWithFormat:@"%@.",items[0]];
                NSString *subtitle = [NSString stringWithFormat:@"%@",items[1]];
                NSString *ammount = [NSString stringWithFormat:@"$%@",itemAmmount[1]];
                subtitle = [subtitle stringByReplacingOccurrencesOfString:@" $" withString:@""];
                subtitle = [subtitle stringByReplacingOccurrencesOfString:itemAmmount[1] withString:@""];
                [self showNormalAlert:title subtitle:subtitle ammount:ammount setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
               // [_addButton setUserInteractionEnabled:YES];
                [self hideErrorView];
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:nil andSetCancel:nil];
        [hud dismiss];
    }];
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

- (void)keyboardWillShow:(NSNotification *)notification {
    CGSize keyboardSize = [[[notification userInfo] objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    
    float newVerticalPosition = -keyboardSize.height;
    
    [self moveFrameToVerticalPosition:newVerticalPosition forDuration:0.3f];
}


- (void)keyboardWillHide:(NSNotification *)notification {
    [self moveFrameToVerticalPosition:0.0f forDuration:0.3f];
}


- (void)moveFrameToVerticalPosition:(float)position forDuration:(float)duration {
    CGRect frame = self.view.frame;
    frame.origin.y = position;
    
    [UIView animateWithDuration:duration animations:^{
        self.view.frame = frame;
    }];
}

@end

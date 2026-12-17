//
//  PayViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "PayViewController.h"
#import "LoansSavingFoundFacade.h"
#import "Payments.h"
#import "RetiroVO.h"
#import "AlertSavingsViewController.h"

@interface PayViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    NSMutableArray *paymentArray;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *payButton;

@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@property (strong, nonatomic) IBOutlet UIView *contentView;

@property (weak, nonatomic) IBOutlet UILabel *curtAccAmmLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalSavingsAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *workersPaymentAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *purchaseMarginAmmountlabel;
@property (weak, nonatomic) IBOutlet UILabel *companyPaymentAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *workersPaymentLabel;
@property (weak, nonatomic) IBOutlet UILabel *companyPaymentLabel;

@property (weak, nonatomic) IBOutlet UILabel *selCuAccLabel;
@property (weak, nonatomic) IBOutlet UILabel *subrayador;
@property (weak, nonatomic) IBOutlet UILabel *selectAdditionalSavingsLabel;
@property (weak, nonatomic) IBOutlet UILabel *selectAdditional;
@property (weak, nonatomic) IBOutlet UILabel *selectWorkersPaymentLabel;
@property (weak, nonatomic) IBOutlet UILabel *selectWorkers;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *processAmmountHeight;

@property (weak, nonatomic) IBOutlet UILabel *processLabel;
@property (weak, nonatomic) IBOutlet UILabel *processAmmountLabel;
@property (weak, nonatomic) IBOutlet UITextField *ammountTextField;

@property (nonatomic) BOOL normalViewOn;
@property (weak, nonatomic) IBOutlet UILabel *totalLabel;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *savingsView;
@property (nonatomic) BOOL fromButtonAction;
@property (strong, nonatomic) NSNumber *payTotal;
@property (weak, nonatomic) IBOutlet UILabel *abonoChangeLabel;
@property (nonatomic) BOOL fondoOn;
@property (nonatomic) BOOL fondoOFF;

@property UITapGestureRecognizer *currentTap;
@property UITapGestureRecognizer *savingsTap;
@property UITapGestureRecognizer *workersTap;

@property (weak, nonatomic) IBOutlet UIButton *selectPaymentButton;
@property (weak, nonatomic) IBOutlet UIButton *selectPaymentImageButton;

@property (nonatomic, assign) int claveRetiro;
@property (strong, nonatomic) NSString *selectAccountToPay;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;

@property (nonatomic, assign) double valueCuenta;
@property (nonatomic, assign) double valueAhorro;
@property (nonatomic, assign) double valueFondo;

@property (strong, nonatomic) NSString *serviceMessage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation PayViewController

//MODULO DE PAGO DE FONDO DE AHORRO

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
    [timer sendVisits:@"9" access:@"2"];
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
    _curtAccAmmLabel.text = _cuentaString;
    _additionalSavingsAmmountLabel.text = _ahorroString;;
    _workersPaymentAmmountLabel.text = _fondoTrabajadorString;
    _purchaseMarginAmmountlabel.text = _margenCreditoString;
    _companyPaymentAmmountLabel.text = _fondoEmpresaString;
    
    _fondoEmpresaString = [_fondoEmpresaString stringByReplacingOccurrencesOfString:@"," withString:@""];
    _fondoEmpresaString = [_fondoEmpresaString stringByReplacingOccurrencesOfString:@"$" withString:@""];
    
    _fondoTrabajadorString = [_fondoTrabajadorString stringByReplacingOccurrencesOfString:@"," withString:@""];
    _fondoTrabajadorString = [_fondoTrabajadorString stringByReplacingOccurrencesOfString:@"$" withString:@""];
    
    double company = [_fondoEmpresaString doubleValue];
    double worker = [_fondoTrabajadorString doubleValue];
    
    if (worker >= company) {
        _fondoOFF = YES;
        [_companyPaymentAmmountLabel setHidden:YES];
        [_companyPaymentLabel setHidden:YES];
        [_workersPaymentLabel setHidden:YES];
        [_workersPaymentAmmountLabel setHidden:YES];
        _selectWorkersPaymentLabel.text = _selectAdditionalSavingsLabel.text;
        _selectWorkersPaymentLabel.tag = _selectAdditionalSavingsLabel.tag;
        [_selectAdditionalSavingsLabel setHidden:YES];
        [_selectAdditionalSavingsLabel setUserInteractionEnabled:NO];
    } else {
        _fondoOn = YES;
        [_companyPaymentAmmountLabel setHidden:NO];
        [_companyPaymentLabel setHidden:NO];
        [_workersPaymentLabel setHidden:NO];
        [_workersPaymentAmmountLabel setHidden:NO];
    }
    
    _payTotal = [[NSNumber alloc] init];
    _selectAccountToPay = [[NSString alloc] init];
    paymentArray = [[NSMutableArray alloc] init];
    
    
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _selectAccountToPay = @"Cuenta";
    [self setTappers];
    [self connectedPayments];
    _ammountTextField.delegate = self;
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self registerForKeyboardNotifications];
    [_scrollView addSubview:_contentView];
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height)];
    if (_normalViewOn == YES) {
        [_scrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    } else {
        [_scrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    }
    
    _payButton.layer.cornerRadius = 5;
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _savingsView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.11f].CGColor;
    _savingsView.layer.shadowOffset = CGSizeMake(3, 4);
    _savingsView.layer.shadowOpacity = 1;
    _savingsView.layer.shadowRadius = 10;
}


#pragma mark - IBActions
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)payAction:(id)sender {
    [_payButton setUserInteractionEnabled:NO];
    if ([_payTotal doubleValue] <= 0) {
        [_payButton setUserInteractionEnabled:YES];
        [self showErrorlAlert:@"Ingresa una cantidad mayor a $0.00" setAcceptBlock:nil andSetCancel:nil];
        return;
    }
    NSString *workersPay;
    NSString *paymentMethod = [_selectPaymentButton titleForState:UIControlStateNormal];
    if ([paymentMethod containsString:@"Ahorro"]) {
        workersPay = _ahorroString;
    } else if ([_selectPaymentButton.titleLabel.text containsString:@"Margen"]) {
        workersPay = _margenCreditoString;
    }
    
    workersPay = [workersPay stringByReplacingOccurrencesOfString:@"," withString:@""];
    workersPay = [workersPay stringByReplacingOccurrencesOfString:@"$" withString:@""];
    double workersValue = [workersPay doubleValue];
    
    if ([_payTotal doubleValue] > workersValue) {
        [_payButton setUserInteractionEnabled:YES];
        [self showErrorlAlert:@"No cuenta con saldo disponible" setAcceptBlock:nil andSetCancel:nil];
    } else {
        [self showSavingsAlert:_ammountTextField.text method:_selectPaymentButton.titleLabel.text setAcceptBlock:^{[self sendPay];} andSetCancel:^{[_payButton setUserInteractionEnabled:YES];}];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro abonar"];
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

//ENVIO DE PAGO
-(void) sendPay {
    [_payButton setUserInteractionEnabled:YES];
    if ([_selectAccountToPay containsString:@"Cuenta"]) {
        [self sendPay:@"6" cuentaCorriente:_ammountTextField.text ahorro:@"0" fondoEmpleado:@"0" traspaso:@"2"];
    } else if ([_selectAccountToPay containsString:@"Ahorro"]) {
        [self sendPay:@"6" cuentaCorriente:@"0" ahorro:_ammountTextField.text fondoEmpleado:@"0" traspaso:@"1"];
    } else {
        [self sendPay:@"6" cuentaCorriente:@"0" ahorro:@"0" fondoEmpleado:_ammountTextField.text traspaso:@"3"];
    }
}

//ACCIONES DE BOTONES
- (IBAction)paymentAction:(id)sender {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = paymentArray;
        [alert restartView];
        alert.optionsViewHeight.constant = 212;
        alert.optionsTableHeight.constant = 212;
        alert.fromBenefits = YES;
        alert.delegate = self;
        alert.fromSavings = YES;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (IBAction)paymentImageAction:(id)sender {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = paymentArray;
        [alert restartView];
        alert.fromBenefits = YES;
        alert.fromSavings = YES;
        alert.delegate = self;
        alert.optionsViewHeight.constant = 212;
        alert.optionsTableHeight.constant = 212;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (IBAction)reloadAction:(id)sender {
    [self connectedPayments];
}


#pragma mark - Texfield delegate
//DELEGADOS DE TABLEVIEW

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    if (!textField.inputAccessoryView) {
        textField.inputAccessoryView = [self keyboardToolBar];
    }
}

-(void)textFieldDidEndEditing:(UITextField *)textField {
    if ([textField.text isEqualToString:@""]) {
    } else  if ([textField.text containsString:@"."]) {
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
        if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
            return YES;
        }
        
        if (range.length==1 && string.length==0 && (textField.text.length == 2)) {
            textField.text = @"";
            _payTotal = 0;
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
               
                _payTotal = number;
            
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

- (void)registerForKeyboardNotifications
{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWasShown:)
                                                 name:UIKeyboardDidShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillBeHidden:)
                                                 name:UIKeyboardWillHideNotification object:nil];
}

- (void)keyboardWasShown:(NSNotification*)aNotification
{
    NSDictionary* info = [aNotification userInfo];
    CGSize kbSize = [[info objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    UIEdgeInsets contentInsets = UIEdgeInsetsMake(0.0, 0.0, kbSize.height + 15, 0.0);
    self.scrollView.contentInset = contentInsets;
    self.scrollView.scrollIndicatorInsets = contentInsets;
    
    // If active text field is hidden by keyboard, scroll it so it's visible
    // Your application might not need or want this behavior.
    CGRect aRect = self.view.frame;
    aRect.size.height -= kbSize.height;
    /*if (!CGRectContainsPoint(aRect, activeField.frame.origin) ) {
     CGPoint scrollPoint = CGPointMake(0.0, activeField.frame.origin.y-kbSize.height);
     [ self.scrollView setContentOffset:scrollPoint animated:YES];
     }*/
}


// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification
{
    UIEdgeInsets contentInsets = UIEdgeInsetsZero;
    self.scrollView.contentInset = contentInsets;
    self.scrollView.scrollIndicatorInsets = contentInsets;
    
    if ([_ammountTextField.text isEqualToString:@""]) {
        [_payButton setUserInteractionEnabled:NO];
        [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    } else {
        if ([_selectPaymentButton.titleLabel.text containsString:@"Selecciona"]) {
            [_payButton setUserInteractionEnabled:NO];
            [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        } else {
            [_payButton setUserInteractionEnabled:YES];
            [_payButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        }
    }
    double payT = [_payTotal doubleValue];
    _totalLabel.text = [NSString stringWithFormat:@"TOTAL IMPORTE: $%@", [self formatValue:payT]];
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

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [[UIMenuController sharedMenuController] setMenuVisible:NO animated:NO];
    }];
    return [super canPerformAction:action withSender:sender];
}
#pragma mark - Show Alert

-(void) showSavingsAlert:(NSString*)message method:(NSString *)method setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertSavingsViewController *alertPrint = [[AlertSavingsViewController alloc] initWithNibName:@"AlertSavingsViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint setCancelBlock:cancel];
        alertPrint.ammountabel.text = message;
        alertPrint.titleLabel.text = method;
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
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

- (void)connectedPayments {
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService:@"4" margen:nil ahorro:nil];
    } else {
        [self showErrorView];
    }
}

-(void)checkPayments:(NSString*)option key:(NSString*)keyServices {
    [self payments:option key:keyServices];
}

-(void)payments:(NSString *)option key:(NSString*)keyService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade checkPaymentsMethod:idUser service:keyService option:option successBlock:^(id data) {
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
            NSMutableArray *results = [[NSMutableArray alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            for(int i=0;i<result.count;i++) {
                Payments *payment = [[Payments alloc] init];
                payment = [Parser tryParseData:result[i] toObjectOfClass:[Payments class]];
                [results addObject:payment];
            }
            
            if (results.count == 1 || results.count == 0) {
                Payments *payments = [[Payments alloc] init];
                payments = results[0];
                [_selectPaymentButton setTitle:payments.nom_retiro forState:UIControlStateNormal];
                _claveRetiro = payments.clv_retiro;
                [_selectPaymentButton setUserInteractionEnabled:NO];
                [_selectPaymentImageButton setUserInteractionEnabled:NO];
                [_selectPaymentImageButton setHidden:YES];
            } else {
                [_selectPaymentButton setTitle:@"Selecciona un método de pago" forState:UIControlStateNormal];
                [_selectPaymentButton setUserInteractionEnabled:YES];
                [_selectPaymentImageButton setUserInteractionEnabled:YES];
                [_selectPaymentImageButton setHidden:NO];
                paymentArray = results;
            }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self hideErrorView];
                [hud dismiss];
                
            });
        }
    } errorBlock:^(id error) {
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
        [hud dismiss];
    }];
}

-(void)startService:(NSString *)option margen:(NSString*)margenAmmount ahorro:(NSString*)ahorroAmount {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade withdrawConsult:idUser service:option  margenCredito:margenAmmount ahorroAdicional:ahorroAmount successBlock:^(id data) {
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
            if (withdraw.imp_ahorroadiciona == 0 && withdraw.imp_cuentacorriente == 0 && withdraw.imp_fondotrabajador == 0) {
                [self normalView];
                [self checkPayments:@"5" key:@"1"];
                _abonoChangeLabel.text = @"Quiero abonar";
            } else {
                _processLabel.text = withdraw.des_proceso;
                _serviceMessage = withdraw.des_cambiar;
                [hud dismiss];
                _valueAhorro = withdraw.imp_ahorroadicional;
                _valueCuenta = withdraw.imp_cuentacorriente;
                _valueFondo = withdraw.imp_fondotrabajador;
                if (withdraw.imp_ahorroadiciona > 0 && withdraw.imp_cuentacorriente == 0 && withdraw.imp_fondotrabajador == 0) {
                    [self paymentSwitch:1];
                } else if (withdraw.imp_ahorroadiciona == 0 && withdraw.imp_cuentacorriente > 0 && withdraw.imp_fondotrabajador == 0) {
                    [self paymentSwitch:0];
                } else {
                    [self paymentSwitch:2];
                }
                [self processView];
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
                NSString *message = withdraw.des_mensaje;
                if ([message isEqualToString:@""]) {
                } else {
                    [self showPrintsAlert:@"Atención" message:message setAcceptBlock:nil andSetCancel:nil];
                }
            });
        }
    } errorBlock:^(id error) {
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
        [hud dismiss];
    }];
}

-(void)sendPay:(NSString *)option cuentaCorriente:(NSString*)cuenta ahorro:(NSString*)ahorroAmount fondoEmpleado:(NSString*)fondo  traspaso:(NSString*)traspaso {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade sendPayment:idUser service:option fondoTrabajador:fondo ahorroAdicional:ahorroAmount cuentaCorriente:cuenta claveRetiro:[NSString stringWithFormat:@"%d", _claveRetiro] traspaso:traspaso successBlock:^(id data) {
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
                    }
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            RetiroVO *withdraw = [[RetiroVO alloc] init];
            withdraw = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[RetiroVO class]];
            [hud dismiss];
            if (withdraw.clv_clave == 1) {
                [self showNormalAlert:withdraw.des_mensaje folio:[NSString stringWithFormat:@"Folio:%@", withdraw.clv_folio] date:[NSString stringWithFormat:@"Fecha:%@",withdraw.fec_captura] time:[NSString stringWithFormat:@"Hora:%@",withdraw.hrs_captura] setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
            } else {
                [self showErrorlAlert:withdraw.des_mensaje setAcceptBlock:nil andSetCancel:nil];
            }
        }
    } errorBlock:^(id error) {
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:nil andSetCancel:nil];
        [hud dismiss];
    }];
}

-(void)getOption:(NSString*)option idType:(int)idType {
    _claveRetiro = idType;
     [_selectPaymentButton setTitle:option forState:UIControlStateNormal];
    if ([_ammountTextField.text isEqualToString:@""]) {
        [_payButton setUserInteractionEnabled:NO];
        [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    } else {
        [_payButton setUserInteractionEnabled:YES];
        [_payButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
    }
}

-(void)setTappers {
    _currentTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchAccount:)];
    [_currentTap setNumberOfTouchesRequired:1];
    _currentTap.cancelsTouchesInView = NO;
    [_selCuAccLabel addGestureRecognizer:_currentTap];
    
    _savingsTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchAccount:)];
    [_savingsTap setNumberOfTouchesRequired:1];
    _savingsTap.cancelsTouchesInView = NO;
    [_selectAdditionalSavingsLabel addGestureRecognizer:_savingsTap];
    
    _workersTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchAccount:)];
    [_workersTap setNumberOfTouchesRequired:1];
    _workersTap.cancelsTouchesInView = NO;
    [_selectWorkersPaymentLabel addGestureRecognizer:_workersTap];
}

- (void)switchAccount:(UITapGestureRecognizer *) sender {
    _totalLabel.text = @"TOTAL IMPORTE: $0.00";
    UILabel *label = (UILabel*)sender.view;
    [self paymentSwitch:(int)label.tag];
}

-(void)paymentSwitch:(int)idType {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    if (idType == 2 && _fondoOFF == YES) {
        idType = 1;
    }
    if (idType == 0) {
        [self selectCurrentView];
        [self checkPayments:@"5" key:@"1"];
        if (_valueCuenta > 0) {
            _abonoChangeLabel.text = _serviceMessage;
            _processAmmountLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:_valueCuenta]];
        } else {
            _abonoChangeLabel.text = @"Quiero abonar";
        }
        
    } else if (idType == 1) {
        [self savingsPaymentView];
        [self checkPayments:@"5" key:@"2"];
        if (_valueAhorro > 0) {
            _abonoChangeLabel.text = _serviceMessage;
            _processAmmountLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:_valueAhorro]];
        } else {
            _abonoChangeLabel.text = @"Quiero abonar";
        }
        
    } else {
        [self workersPaymentView];
        [self checkPayments:@"5" key:@"3"];
        if (_valueFondo > 0) {
            _abonoChangeLabel.text = _serviceMessage;
            _processAmmountLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:_valueFondo]];
        } else {
            _abonoChangeLabel.text = @"Quiero abonar";
        }
    }
}

#pragma - Views
-(void)normalView {
    _normalViewOn = YES;
//    _abonoChangeLabel.text = @"Quiero abonar";
    _ammountTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa una cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}];
    _processAmmountHeight.constant = 0;
    _processLabelHeight.constant = 0;
}

-(void)processView {
    _normalViewOn = NO;
    _processAmmountHeight.constant = 38;
    _processLabelHeight.constant = 18;
    _ammountTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ingresa otra cantidad" attributes:@{NSFontAttributeName : [UIFont fontWithName:@"Circular-Book" size:16.0]}
                                               ];
}

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_payButton setHidden:YES];
    [_payButton setUserInteractionEnabled:NO];
    [_scrollView setHidden:YES];
    [_scrollView setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_payButton setHidden:NO];
    [_scrollView setHidden:NO];
    [_scrollView setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
}

-(void)selectCurrentView {
    [_selCuAccLabel setTextColor:[UIColor colorNamed:@"Primary"]];
    [_subrayador setHidden:NO];
    [_selCuAccLabel setUserInteractionEnabled:NO];
    
    [_selectAdditionalSavingsLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
    [_selectAdditional setHidden:YES];
    [_selectAdditionalSavingsLabel setUserInteractionEnabled:YES];
    
    [_selectWorkersPaymentLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
    [_selectWorkers setHidden:YES];
    [_selectWorkersPaymentLabel setUserInteractionEnabled:YES];
    _selectAccountToPay = @"Cuenta corriente";
    
    if (_valueCuenta == 0 ) {
        [self normalView];
    } else {
        [self processView];
    }
    
    _ammountTextField.text = @"";
    [_payButton setUserInteractionEnabled:NO];
    [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
}

-(void)savingsPaymentView {
    [_selCuAccLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
    [_subrayador setHidden:YES];
    [_selCuAccLabel setUserInteractionEnabled:YES];

    if (_fondoOn != YES) {
        [_selectAdditionalSavingsLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
        [_selectAdditional setHidden:YES];
        [_selectAdditionalSavingsLabel setUserInteractionEnabled:YES];
        
        [_selectWorkersPaymentLabel setTextColor:[UIColor colorNamed:@"Primary"]];
        [_selectWorkers setHidden:NO];
        [_selectWorkersPaymentLabel setUserInteractionEnabled:NO];
    } else {
        [_selectAdditionalSavingsLabel setTextColor:[UIColor colorNamed:@"Primary"]];
        [_selectAdditional setHidden:NO];
        [_selectAdditionalSavingsLabel setUserInteractionEnabled:NO];
        
        [_selectWorkersPaymentLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
        [_selectWorkers setHidden:YES];
        [_selectWorkersPaymentLabel setUserInteractionEnabled:YES];
    }
    
    _selectAccountToPay = @"Ahorro adicional";
    
    if (_valueAhorro == 0 ) {
        [self normalView];
    } else {
        [self processView];
    }
    
    _ammountTextField.text = @"";
    [_payButton setUserInteractionEnabled:NO];
    [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
}

-(void)workersPaymentView {
    [_selCuAccLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
    [_subrayador setHidden:YES];
    [_selCuAccLabel setUserInteractionEnabled:YES];
    
    [_selectAdditionalSavingsLabel setTextColor:[UIColor colorNamed:@"Text Soft"]];
    [_selectAdditional setHidden:YES];
    [_selectAdditionalSavingsLabel setUserInteractionEnabled:YES];
    
    [_selectWorkersPaymentLabel setTextColor:[UIColor colorNamed:@"Primary"]];
    [_selectWorkers setHidden:NO];
    [_selectWorkersPaymentLabel setUserInteractionEnabled:NO];
    _selectAccountToPay = @"Fondo del trabajador";
    
    if (_valueFondo == 0 ) {
        [self normalView];
    } else {
        [self processView];
    }
    
    _ammountTextField.text = @"";
    [_payButton setUserInteractionEnabled:NO];
    [_payButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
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

@end

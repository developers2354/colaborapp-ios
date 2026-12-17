//
//  Step2CalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "Step2CalculatorViewController.h"
#import "Step3CalculatorViewController.h"
#import "CalculatorWSFacade.h"
#import "Colaborador.h"
#import "RCEasyTipView.h"

@interface Step2CalculatorViewController () {
    YBHud *hud;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScrollView;
@property (strong, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UIButton *dataFoundButton01;
@property (weak, nonatomic) IBOutlet UIButton *dataFoundButton02;
@property (weak, nonatomic) IBOutlet UIButton *dataFoundButton03;
@property (weak, nonatomic) IBOutlet UIButton *dataFoundButton04;
@property (weak, nonatomic) IBOutlet UITextForm *weeksIMSSTextField;
@property (weak, nonatomic) IBOutlet UITextForm *aforeTextField;
@property (weak, nonatomic) IBOutlet UITextForm *voluntaryAforeTextField;
@property (weak, nonatomic) IBOutlet UITextForm *infornavitTextField;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIButton *noButton;
@property (weak, nonatomic) IBOutlet UIButton *continueButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dataViewHeightConstraint;
@property (weak, nonatomic) IBOutlet UIView *dataView;
@property (weak, nonatomic) IBOutlet UILabel *infonavitAmmountLabel;
@property (weak, nonatomic) IBOutlet UIButton *tooltipButton;
@property (weak, nonatomic) IBOutlet UIView *dataContentView;
@property (weak, nonatomic) IBOutlet UIView *contactView;
@property (nonatomic, assign) int ammountSpace;
@property (nonatomic) BOOL checkKBOn;
@property (nonatomic) BOOL cancelOn;
@property (nonatomic) BOOL firstTime;

@end

@implementation Step2CalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
    [self stepService];
    [_mainScrollView addSubview:_contentView];
    _dataViewHeightConstraint.constant = 442;
    _weeksIMSSTextField.delegate = self;
    _aforeTextField.delegate = self;
    _voluntaryAforeTextField.delegate = self;
    _infornavitTextField.delegate = self;
    _ammountSpace = 16;
    _weeksIMSSTextField.text = @"259";
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _firstTime = YES;
    
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (_checkKBOn != YES) {
        [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height-(_ammountSpace))];
        [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height-(_ammountSpace))];
    }
    [self registerForKeyboardNotifications];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _continueButton.layer.cornerRadius = 5;
    _dataView.layer.cornerRadius = 5;
    _dataContentView.layer.cornerRadius = 6;
    _dataView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _dataView.layer.shadowOffset = CGSizeMake(1, 2);
    _dataView.layer.shadowOpacity = 1;
    _dataView.layer.shadowRadius = 6;
    _contactView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _contactView.layer.shadowOffset = CGSizeMake(-1, -2);
    _contactView.layer.shadowOpacity = 1;
    _contactView.layer.shadowRadius = 2;
    _contactView.hidden = YES;
}

#pragma mark - IBAction

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)continueAction:(id)sender {
    Step3CalculatorViewController *navigation = [[Step3CalculatorViewController alloc]initWithNibName:@"Step3CalculatorViewController" bundle:[NSBundle mainBundle]];
    _infoVO.semanasCotizadas = [self checkEmptyString:_weeksIMSSTextField.text];
    _infoVO.saldoAfore = [self checkEmptyString:_aforeTextField.text];
    _infoVO.saldoAhorro = [self checkEmptyString:_voluntaryAforeTextField.text];
    _infoVO.infonavitVigente = _checkKBOn;
    _infoVO.saldoInfonavit = [self checkEmptyString:_infornavitTextField.text];
    navigation.arrayData = _arrayData;
    navigation.infoVO = _infoVO;
    [self.navigationController pushViewController:navigation animated:YES];
}

- (IBAction)dataFounfOpenAction:(id)sender {
    UIButton *button = (UIButton*)sender;
    DataFoundCalculatorInfoViewController *navigation = [[DataFoundCalculatorInfoViewController alloc]initWithNibName:@"DataFoundCalculatorInfoViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    navigation.option = (int)button.tag;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (IBAction)okAction:(id)sender {
    _checkKBOn = NO;
    [_infonavitAmmountLabel setHidden:YES];
    [_infornavitTextField setHidden:YES];
    [_dataFoundButton04 setHidden:YES];
    [_okButton setImage:[UIImage imageNamed:@"checkBoxOn"] forState: UIControlStateNormal];
    [_noButton setImage:[UIImage imageNamed:@"checkBox"] forState: UIControlStateNormal];
    [_okButton setUserInteractionEnabled:NO];
    [_noButton setUserInteractionEnabled:YES];
    [_continueButton setUserInteractionEnabled:YES];
    [_continueButton setAlpha:1.0];
    if (_firstTime != YES) {
        _dataViewHeightConstraint.constant = 442;
        _ammountSpace = 16;
    } else {
        _ammountSpace = 0;
    }
//    [self viewDidLayoutSubviews];
    _firstTime = NO;
}

- (IBAction)noAction:(id)sender {
    _checkKBOn = NO;
    _firstTime = NO;
    [_noButton setImage:[UIImage imageNamed:@"checkBoxOn"] forState: UIControlStateNormal];
    [_okButton setImage:[UIImage imageNamed:@"checkBox"] forState: UIControlStateNormal];
    _ammountSpace = -16;
    _dataViewHeightConstraint.constant = 524;
    [_infonavitAmmountLabel setHidden:NO];
    [_infornavitTextField setHidden:NO];
    [_dataFoundButton04 setHidden:NO];
    [_okButton setUserInteractionEnabled:YES];
    [_noButton setUserInteractionEnabled:NO];
    [_continueButton setUserInteractionEnabled:YES];
    [_continueButton setAlpha:1.0];
//    [self viewDidLayoutSubviews];
}

- (IBAction)tooltipButtonAction:(id)sender {
    _checkKBOn = YES;
    RCEasyTipPreferences *preferences = [[RCEasyTipPreferences alloc] initWithDefaultPreferences];
    preferences.drawing.backgroundColor = [Colors coppelBlueWashed];
    preferences.drawing.arrowPostion = Top;
    preferences.shouldDismissOnTouchOutside = YES;
    preferences.drawing.textAlignment= NSTextAlignmentLeft;
    preferences.drawing.font = [UIFont fontWithName:@"Circular-Book" size:16.0];
//        preferences.drawing.arrowHeight = _startCalculatorButton.frame.size.height * -32;
    preferences.animating.showDuration = 1.5;
    preferences.animating.dismissDuration = 1.5;
    preferences.animating.dismissTransform = CGAffineTransformMakeTranslation(0, -15);
    preferences.animating.showInitialTransform = CGAffineTransformMakeTranslation(0, -15);
    
    RCEasyTipView *tipView = [[RCEasyTipView alloc] initWithPreferences:preferences];
    tipView.text = @"En caso de tener un crédito Infonavit, el cálculo no tomará en cuenta dicho saldo.";
    [tipView showAnimated:YES forView:_tooltipButton withinSuperView:self.view];
}

- (void)closeModal {
    [self dismissViewControllerAnimated:YES completion:nil];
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
    _checkKBOn = YES;
    NSDictionary* info = [aNotification userInfo];
    CGSize kbSize = [[info objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    UIEdgeInsets contentInsets = UIEdgeInsetsMake(0.0, 0.0, kbSize.height + 15, 0.0);
    self.mainScrollView.contentInset = contentInsets;
    self.mainScrollView.scrollIndicatorInsets = contentInsets;
    
    // If active text field is hidden by keyboard, scroll it so it's visible
    // Your application might not need or want this behavior.
    CGRect aRect = self.view.frame;
    aRect.size.height -= kbSize.height;
    /*if (!CGRectContainsPoint(aRect, activeField.frame.origin) ) {
     CGPoint scrollPoint = CGPointMake(0.0, activeField.frame.origin.y-kbSize.height);
     [ self.scrollView setContentOffset:scrollPoint animated:YES];
     }*/
}

-(void)cancelToolbar {
    _cancelOn = YES;
    [self resignFirstResponder];
    [self.view endEditing:YES];
}

-(void)applyToolbar {
    [self resignFirstResponder];
    [self.view endEditing:YES];
}

- (UIToolbar *)keyboardToolBar {
    UIToolbar* numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, 50)];
    UIBarButtonItem *flexibleItem = [[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    UIBarButtonItem *item1 = [[UIBarButtonItem alloc]initWithTitle:@"Aplicar" style:UIBarButtonItemStyleDone target:self action:@selector(applyToolbar)];
    [item1 setTintColor:[UIColor whiteColor]];
    UIBarButtonItem *item2 = [[UIBarButtonItem alloc]initWithTitle:@"Cancelar" style:UIBarButtonItemStyleDone target:self action:@selector(cancelToolbar)];
    [item2 setTintColor:[UIColor whiteColor]];
    [numberToolbar setBarTintColor:[UIColor colorWithRed:0.0f / 255.0f green:89.0f / 255.0f blue:156.0f / 255.0f alpha:0.35f]];
    numberToolbar.items = [NSArray arrayWithObjects:
                           item2,
                           flexibleItem,
                           item1,
                           nil];
    [numberToolbar sizeToFit];
    return numberToolbar;
}

// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification {
    UIEdgeInsets contentInsets = UIEdgeInsetsZero;
    self.mainScrollView.contentInset = contentInsets;
    self.mainScrollView.scrollIndicatorInsets = contentInsets;
    _checkKBOn = YES;
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    if (!textField.inputAccessoryView) {
        textField.inputAccessoryView = [self keyboardToolBar];
    }
}

//DELEGADOS DE TEXTFIELDS
-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField.returnKeyType != UIReturnKeyNext) {
        [textField resignFirstResponder];
    }
    return NO;
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (_cancelOn == YES) {
        if (textField.tag > 0) {
            textField.text = @"";
        } else {
            textField.text = @"";
        }
        _cancelOn = NO;
    } else {
        if (textField.tag > 0) {
            NSString *valueTextField = textField.text;
            valueTextField = [valueTextField stringByReplacingOccurrencesOfString:@"$" withString:@""];
            valueTextField = [valueTextField stringByReplacingOccurrencesOfString:@"," withString:@""];
            if (valueTextField.length <= 9) {
                
            } else {
                long valueDouble = [valueTextField longLongValue];
                ////NSLog(@"%ld", valueDouble);
            }
            long value = [valueTextField longLongValue];
            NSString *valueText = [self formatValue:value];
            if ([valueText isEqualToString:@"0"]) {
                valueText = @"";
                textField.text = [NSString stringWithFormat:@"%@", valueText];
            } else {
                textField.text = [NSString stringWithFormat:@"$%@", valueText];
            }
        } else {
            if ([textField.text isEqualToString:@""]) {
                textField.text = @"";
            } else {
                int value = [textField.text intValue];
                NSString *valueText = [self formatValue:value];
                valueText = [valueText stringByReplacingOccurrencesOfString:@"$" withString:@""];
                textField.text = valueText;
            }
        }
    }
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        } else {
            textField.text = [textField.text stringByReplacingOccurrencesOfString:@"," withString:@""];
            if (textField.tag == 0){
                if (textField.text.length > 4 && range.length!=1 && string.length!=0) {
                    return  NO;
                } else {
                    return YES;
                }
            } else {
                if (textField.text.length > 8 && range.length!=1 && string.length!=0) {
                    return  NO;
                } else {
                    return YES;
                }
            }
            return YES;
        }
    }
    return YES;
}

- (NSString*)formatValue:(long)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    NSString *totalValue = [NSString stringWithFormat:@"%ld", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

-(void)callService {
    NSString *valueString = [SimplePersistance GetUserInfo].Nss;
    long nss = [valueString longLongValue];
    [CalculatorWSFacade weeksCalculation:nss seniority:_saveDate successBlock:^(id data) {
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        }else{
            NSString *numbers = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"semanasCotizadas"];
            _weeksIMSSTextField.text = [NSString stringWithFormat:@"%@", numbers];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)stepService {
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *name = [NSString stringWithFormat:@"%@", colaborador.name];
    [CalculatorWSFacade stepService:idUser name:name step:2 successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
           // //NSLog(@"Service error");
        }else{
            ////NSLog(@"Service success 2");
        }
    } errorBlock:^(id error) {
        [hud dismiss];
    }];
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self callService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

- (NSString*)checkEmptyString:(NSString*)string {
    NSString *valueString = string;
    if ([valueString isEqualToString:@""]) {
        valueString = @"0";
    } else {
        valueString = [valueString stringByReplacingOccurrencesOfString:@"$" withString:@""];
    }
    return valueString;
}

@end

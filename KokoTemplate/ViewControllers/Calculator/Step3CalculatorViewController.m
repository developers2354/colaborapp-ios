//
//  Step3CalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "Step3CalculatorViewController.h"
#import "Step4ResumeCalculatorViewController.h"
#import "CalculatorWSFacade.h"
#import "Colaborador.h"

@interface Step3CalculatorViewController () {
    UIPickerView *pickerView;
    NSArray *items;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScrollView;
@property (strong, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet Customslider *ageSlider;
@property (weak, nonatomic) IBOutlet UILabel *fristBackGround;
@property (weak, nonatomic) IBOutlet UILabel *secondBackGround;
@property (weak, nonatomic) IBOutlet UILabel *thirdBackGround;
@property (weak, nonatomic) IBOutlet UILabel *fouthBackGround;

@property (weak, nonatomic) IBOutlet UILabel *ageLabel;
@property (weak, nonatomic) IBOutlet UILabel *ammountLabel;
@property (weak, nonatomic) IBOutlet UITextField *percertangeTextField;
@property (weak, nonatomic) IBOutlet UIView *ageViewMain;
@property (weak, nonatomic) IBOutlet UIButton *continueButton;
@property (weak, nonatomic) IBOutlet UIView *ageTitleView;
@property (weak, nonatomic) IBOutlet UIView *savingsMainView;
@property (weak, nonatomic) IBOutlet UIView *savingsTitleView;
@property (weak, nonatomic) IBOutlet UIView *contactView;
@property (weak, nonatomic) IBOutlet UIButton *ageToolTipButton;
@property (weak, nonatomic) IBOutlet UIButton *percentageToolTipButton;
@property (strong, nonatomic) NSString *saveValue;
@property (strong, nonatomic) NSString *saveRowValue;
@property (strong, nonatomic) NSString *savePercentage;
@property (strong, nonatomic) NSString *saveRowPercentage;
@property (nonatomic) BOOL checkOn;

@end

@implementation Step3CalculatorViewController

- (void)viewDidLoad {
    [self stepService];
    [_mainScrollView addSubview:_contentView];
    [_ageToolTipButton setExclusiveTouch:YES];
    [_ageSlider setContinuous:YES];
    _ageSlider.showTooltip = YES;
    _ageSlider.delegate = self;
    [_percentageToolTipButton setExclusiveTouch:YES];
    [_continueButton setExclusiveTouch:YES];
    items = @[@"0", @"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"10", @"11", @"12", @"13", @"14", @"15", @"16", @"17", @"18", @"19", @"20", @"21", @"22", @"23", @"24", @"25", @"26", @"27", @"28", @"29", @"30"];
    _ageSlider.showTooltip = YES;
    _percertangeTextField.delegate = self;
    pickerView = [[UIPickerView alloc]init];
    pickerView.delegate = self;
    pickerView.dataSource = self;
    pickerView.showsSelectionIndicator = YES;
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
    _percertangeTextField.inputView = pickerView;
    [_percertangeTextField  setInputAccessoryView:numberToolbar];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    _saveValue = [[NSString alloc] init];
    _saveRowValue = [[NSString alloc] init];
    _savePercentage = [[NSString alloc] init];
    _saveRowPercentage = [[NSString alloc] init];
    int ageValue = 60;
    _infoVO.ageRetire = 60;
    if (_infoVO.ageNumber > ageValue) {
        [UIView animateWithDuration:0.0 animations:^{
            self.ageSlider.value = _infoVO.ageNumber;
            [self sliderBarUIChange:_infoVO.ageNumber];
            int valueX = [self getPositionSlider] - 37;
            }];
        ageValue = _infoVO.ageNumber;
        _ageLabel.text = [NSString stringWithFormat:@"%d años", ageValue];
    }
    [_ageSlider showInitialValue];
    [self.view addGestureRecognizer:tapper];
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
    [_continueButton setUserInteractionEnabled:YES];
    [_percertangeTextField setUserInteractionEnabled:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:YES];
    [_percertangeTextField resignFirstResponder];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height)];
    [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _continueButton.layer.cornerRadius = 5;
    
    _ageTitleView.layer.cornerRadius = 4;
    _ageViewMain.layer.cornerRadius = 6;
    _ageTitleView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _ageTitleView.layer.shadowOffset = CGSizeMake(1, 1);
    _ageTitleView.layer.shadowOpacity = 1;
    _ageTitleView.layer.shadowRadius = 1;
    _ageViewMain.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _ageViewMain.layer.shadowOffset = CGSizeMake(1, 2);
    _ageViewMain.layer.shadowOpacity = 1;
    _ageViewMain.layer.shadowRadius = 6;
    
    _savingsTitleView.layer.cornerRadius = 4;
    _savingsMainView.layer.cornerRadius = 6;
    _savingsTitleView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _savingsTitleView.layer.shadowOffset = CGSizeMake(1, 1);
    _savingsTitleView.layer.shadowOpacity = 1;
    _savingsTitleView.layer.shadowRadius = 1;
    _savingsMainView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _savingsMainView.layer.shadowOffset = CGSizeMake(1, 2);
    _savingsMainView.layer.shadowOpacity = 1;
    _savingsMainView.layer.shadowRadius = 6;
    
    _contactView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _contactView.layer.shadowOffset = CGSizeMake(-1, -2);
    _contactView.layer.shadowOpacity = 1;
    _contactView.layer.shadowRadius = 2;
    _contactView.hidden = YES;
}

-(void)cancelToolbar {
    _percertangeTextField.text = _saveValue;
    _ammountLabel.text = _savePercentage;
    [self resignFirstResponder];
    [self.view endEditing:YES];
    [_continueButton setUserInteractionEnabled:YES];
}

-(void)applyToolbar {
    _percertangeTextField.text = _saveRowValue;
    _ammountLabel.text = _saveRowPercentage;
    [self resignFirstResponder];
    [self.view endEditing:YES];
    [_continueButton setUserInteractionEnabled:YES];
}

#pragma mark - IBActions

- (IBAction)toolTipAgeAction:(id)sender {
    [_ageToolTipButton setUserInteractionEnabled:NO];
    [_percentageToolTipButton setUserInteractionEnabled:NO];
    [self showToolTip:sender message:@"Elige una edad entre 60 y 65 años."];
}

- (IBAction)toolTipSavingsAction:(id)sender {
    [_ageToolTipButton setUserInteractionEnabled:NO];
    [_percentageToolTipButton setUserInteractionEnabled:NO];
    [self showToolTip:sender message:@"Porcentaje de tu sueldo que deseas ahorrar voluntariamente de forma mensual. Máximo 30% de tu sueldo."];
}

- (IBAction)sliderAction:(id)sender {
    UISlider * slider = sender;
    _ageLabel.text = [NSString stringWithFormat:@"%d años", (int)slider.value];
    _infoVO.ageRetire = (int)slider.value;
    [self sliderBarUIChange:(int)slider.value];
}


- (IBAction)continueAction:(id)sender {
    [_percertangeTextField setUserInteractionEnabled:NO];
    InformationModalCalculatorViewController *navigation = [[InformationModalCalculatorViewController alloc]initWithNibName:@"InformationModalCalculatorViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    navigation.checkOn = YES;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(int)getPositionSlider {

    CGRect trackRect = [self.ageSlider trackRectForBounds:self.ageSlider.bounds];
    CGRect thumbRect = [self.ageSlider thumbRectForBounds:self.ageSlider.bounds
                                             trackRect:trackRect
                                                 value:self.ageSlider.value];
    return (int)thumbRect.origin.x;
 }

-(void)sliderBarUIChange:(int)value {
    UIColor *blueColor = [UIColor colorNamed:@"Text_Highlights"];
    if (value == 60) {
        [_fristBackGround setBackgroundColor:blueColor];
        [_secondBackGround setBackgroundColor:blueColor];
        [_thirdBackGround setBackgroundColor:blueColor];
        [_fouthBackGround setBackgroundColor:blueColor];
    }else if (value == 61) {
        [_fristBackGround setBackgroundColor:[UIColor whiteColor]];
        [_secondBackGround setBackgroundColor:blueColor];
        [_thirdBackGround setBackgroundColor:blueColor];
        [_fouthBackGround setBackgroundColor:blueColor];
    } else if (value == 62) {
        [_fristBackGround setBackgroundColor:[UIColor whiteColor]];
        [_secondBackGround setBackgroundColor:[UIColor whiteColor]];
        [_thirdBackGround setBackgroundColor:blueColor];
        [_fouthBackGround setBackgroundColor:blueColor];
    } else if (value == 63) {
        [_fristBackGround setBackgroundColor:[UIColor whiteColor]];
        [_secondBackGround setBackgroundColor:[UIColor whiteColor]];
        [_thirdBackGround setBackgroundColor:[UIColor whiteColor]];
        [_fouthBackGround setBackgroundColor:blueColor];
    } else if (value >= 64) {
        [_fristBackGround setBackgroundColor:[UIColor whiteColor]];
        [_secondBackGround setBackgroundColor:[UIColor whiteColor]];
        [_thirdBackGround setBackgroundColor:[UIColor whiteColor]];
        [_fouthBackGround setBackgroundColor:[UIColor whiteColor]];
    }
}

#pragma mark - PickerView Protocols

- (NSInteger)numberOfComponentsInPickerView:(nonnull UIPickerView *)pickerView {
    return 1;
}

- (NSInteger)pickerView:(nonnull UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    _saveValue = _percertangeTextField.text;
    _savePercentage = _ammountLabel.text;
    [_continueButton setUserInteractionEnabled:NO];
    
    return items.count;
}

-(NSString*)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
    _saveRowValue = [NSString stringWithFormat:@"%@%%", items[row]];
    _saveRowPercentage = [NSString stringWithFormat:@"%@", [self getPercentageValue: [items[row] intValue]]];
    _checkOn = YES;
    _infoVO.percentageValue = [NSString stringWithFormat:@"%@", [self getPercentageValue: [items[row] intValue]]];
    return [NSString stringWithFormat:@"%@%%", items[row]];
}

-(void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    _saveRowValue = [NSString stringWithFormat:@"%@%%", items[row]];
    _saveRowPercentage = [NSString stringWithFormat:@"%@", [self getPercentageValue: [items[row] intValue]]];
    _percertangeTextField.text = [NSString stringWithFormat:@"%@%%", items[row]];
    _ammountLabel.text = [NSString stringWithFormat:@"%@", [self getPercentageValue: [items[row] intValue]]];
    _infoVO.percentageValue = [NSString stringWithFormat:@"%@", [self getPercentageValue: [items[row] intValue]]];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    for (int i=0; i<items.count; i++) {
        NSString *checkString = _percertangeTextField.text;
        checkString = [checkString stringByReplacingOccurrencesOfString:@"%" withString:@""];
        if ([checkString isEqualToString:items[i]]) {
            [pickerView selectRow:i inComponent:0 animated:NO];
            break;
        }
    }
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    _checkOn = NO;
}

- (NSString*)getPercentageValue:(int)useValue {
    NSArray *dataArray = [_infoVO.imp_salariomensual componentsSeparatedByString:@"."];
    NSString *valueString = [NSString stringWithFormat:@"%@", dataArray[0]];
    valueString = [valueString stringByReplacingOccurrencesOfString:@"." withString:@""];
    int value = [valueString intValue];
    int percentageValue = useValue;
    float valueFloat = 0.0;
    NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc] init];
    numberFormatter.numberStyle = NSNumberFormatterDecimalStyle;
    valueFloat = [numberFormatter numberFromString:[NSString stringWithFormat:@"%d",percentageValue]].floatValue;
    valueFloat = valueFloat/100;
    float percentageMulti = value*valueFloat;
    return [NSString stringWithFormat:@"$%@ MXN", [self formatValue:(int)percentageMulti]];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    if (_checkOn == TRUE) {
        _percertangeTextField.text = _saveRowValue;
        _ammountLabel.text = _saveRowPercentage;
        [_percertangeTextField resignFirstResponder];
        [_continueButton setUserInteractionEnabled:YES];
    }
}

-(void)showToolTip:(id)sender message:(NSString*)message {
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
    tipView.text = message;
    tipView.delegate = self;
    [tipView showAnimated:YES forView:sender withinSuperView:self.view];
}

- (void)didDismissTip:(RCEasyTipView *)tipView {
    [_ageToolTipButton setUserInteractionEnabled:YES];
    [_percentageToolTipButton setUserInteractionEnabled:YES];
}

- (void)closeModal {
    [self dismissViewControllerAnimated:YES completion:nil];
    Step4ResumeCalculatorViewController *contentView = [[Step4ResumeCalculatorViewController alloc]initWithNibName:@"Step4ResumeCalculatorViewController" bundle:[NSBundle mainBundle]];
    contentView.infoVO = _infoVO;
    contentView.arrayData = _arrayData;
    contentView.ageValue = (int)_ageSlider.value;
    contentView.percentage = [_percertangeTextField.text intValue];
    [self.navigationController pushViewController:contentView animated:YES];
    
}

- (void)beginSlider {
//    [_initialValueImage setHidden:YES];
}

- (NSString*)formatValue:(int)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    NSString *totalValue = [NSString stringWithFormat:@"%d", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

-(void)stepService {
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *name = [NSString stringWithFormat:@"%@", colaborador.name];
    [CalculatorWSFacade stepService:idUser name:name step:3 successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            ////NSLog(@"Service error");
        }else{
            ////NSLog(@"Service success 3");
        }
    } errorBlock:^(id error) {
        // ERROR
       // //NSLog(@"Service error");
    }];
}

@end

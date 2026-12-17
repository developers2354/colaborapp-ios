//
//  AlertBenefitsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "AlertBenefitsViewController.h"
#import "BenefitsStateCityVO.h"

@interface AlertBenefitsViewController () {
    UITapGestureRecognizer *tapGestureState;
    NSMutableArray *stateArray;
    NSMutableArray *cityArray;
    YBHud *hud;
}
@property (weak, nonatomic) IBOutlet UILabel *messageLabel;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIButton *skipButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topViewConstraint;
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UIView *mainView;
@property (strong, nonatomic) NSString *stateString;
@property (strong, nonatomic) NSString *cityString;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UITextFormWhiteLine *stateTextField;
@property (weak, nonatomic) IBOutlet UITextFormWhiteLine *cityTextField;
@property (weak, nonatomic) IBOutlet UIImageView *arrowImageState;
@property (weak, nonatomic) IBOutlet UIImageView *arrowImageCity;

@end

@implementation AlertBenefitsViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    stateArray = [[NSMutableArray alloc] init];
    cityArray = [[NSMutableArray alloc] init];
    if (IS_IPHONE_5) {
        _topViewConstraint.constant = 120;
    }
    // Do any additional setup after loading the view from its nib.
    [self setStyles];
    if (_changeCityBool == YES) {
        [self selectStateMode];
        [self setTappers];
    }
}

- (IBAction)okAction:(id)sender {
    if (_changeCityBool != YES) {
        [delegate activeLocalization:YES];
        [self dismissViewControllerAnimated:YES completion:nil];
    } else {
        if ([self textFieldsValidation]) {
            [delegate changeCityValues:_stateString numCity:_cityString nameCity:_cityTextField.text];
            [self dismissViewControllerAnimated:YES completion:nil];
        }
    }
}

- (IBAction)skipAction:(id)sender {
    if (_changeCityBool != YES) {
        [delegate activeLocalization:NO];
        [self dismissViewControllerAnimated:YES completion:nil];
    } else {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

#pragma mark - Styles

-(void)setStyles {
    _okButton.layer.cornerRadius = 5;
    _skipButton.layer.cornerRadius = 5;
    _stateTextField.tag = 1;
    _cityTextField.tag = 2;
    
    [_stateTextField setTextColor:[UIColor whiteColor]];
    
    NSMutableAttributedString *placeholderAttributedString = [[NSMutableAttributedString alloc] initWithAttributedString:_stateTextField.attributedPlaceholder];
    [placeholderAttributedString addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:NSMakeRange(0, [placeholderAttributedString length])];
    
    NSMutableAttributedString *placeholderAttributed = [[NSMutableAttributedString alloc] initWithAttributedString:_cityTextField.attributedPlaceholder];
    [placeholderAttributed addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:NSMakeRange(0, [placeholderAttributed length])];
    
    _stateTextField.attributedPlaceholder = placeholderAttributedString;
    _cityTextField.attributedPlaceholder = placeholderAttributed;
    
    _stateTextField.returnKeyType = UIReturnKeyDone;
    
    [_cityTextField setTextColor:[UIColor whiteColor]];
    
    _cityTextField.returnKeyType = UIReturnKeyDone;
}

-(void)setTappers {
    tapGestureState = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [tapGestureState setNumberOfTouchesRequired:1];
    tapGestureState.cancelsTouchesInView = NO;
    [_stateTextField addGestureRecognizer:tapGestureState];
    
    tapGestureState = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [tapGestureState setNumberOfTouchesRequired:1];
    tapGestureState.cancelsTouchesInView = NO;
    [_cityTextField addGestureRecognizer:tapGestureState];
}


-(void)selectStateMode {
    [_titleLabel setHidden:NO];
    [_stateTextField setHidden:NO];
    [_cityTextField setHidden:NO];
    [_arrowImageState setHidden:NO];
    [_arrowImageCity setHidden:NO];
    [_stateTextField setUserInteractionEnabled:YES];
//    [_cityTextField setUserInteractionEnabled:YES];
    
    [_iconImage setHidden:YES];
    [_messageLabel setHidden:YES];
    [_okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
    [_skipButton setTitle:@"Cancelar" forState:UIControlStateNormal];
    
    [self startServiceState];
}

-(void)startServiceState {
    [self serviceParams:@"1" state:nil city:nil service:nil company:nil search:nil latitud:nil longitude:nil];
}

-(void)startServiceCity:(NSString*)stateNumber {
    [self serviceParams:@"2" state:stateNumber city:nil service:nil company:nil search:nil latitud:nil longitude:nil];
}

-(void)serviceParams:(NSString*)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude {
    [BenefitsMainWSFacade beneficiosMain:requestNumber state:stateNumber city:cityNumber service:keyService company:companyID search:searchText latitud:latitud longitude:longitude successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR

            AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
            alert.modalPresentationStyle = UIModalPresentationFullScreen;
            alert.modalPresentationStyle = UIModalPresentationCustom;
            [self presentViewController:alert animated:YES completion:nil];
            [alert restartView];
            [alert imageHidden];
            [alert buttonCancelHidden];
            [hud dismiss];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [alert setOkButton:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    [self dismissViewControllerAnimated:YES completion:nil];
                    [delegate expireSession];
                }
            }];
            if ([errorCode isEqualToString:@"-6"]) {
                alert.lblTitle.text = @"Alerta";
                alert.lblMessage.text = @"La sesión ha expirado";
            } else {
                alert.lblTitle.text = @"Alerta";
                alert.lblMessage.text = @"Servicio no disponible en este momento, intente más tarde";
            }
        } else {
            NSMutableArray *results = [[NSMutableArray alloc] init];
            NSMutableArray *result;
            if ([requestNumber isEqualToString:@"1"]) {
                result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Estados"];
            } else {
                result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Ciudades"];
            }
            
            for(int i=0;i<result.count;i++) {
                BenefitsStateCityVO *stateListVO = [[BenefitsStateCityVO alloc] init];
                stateListVO = [Parser tryParseData:result[i] toObjectOfClass:[BenefitsStateCityVO class]];
                [results addObject:stateListVO];
            }
            
            if ([requestNumber isEqualToString:@"1"]) {
                stateArray = results;
            } else {
                cityArray = results;
                [_cityTextField setUserInteractionEnabled:YES];
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
//        [self showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{[self backNavigation];} btnCancel:NO andSetCancel:nil];
    }];
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    //Check
    UITextFormWhiteLine *textField = (UITextFormWhiteLine*)sender.view;
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
        [self openOptions:(int)textField.tag andMessage:[self getArray:(int)textField.tag]];
    }];
    [handle handleSingleTap:sender];
}

-(NSMutableArray*)getArray:(int)idType {
    if (idType == 1) {
        return stateArray;
    } else {
        return cityArray;
    }
}

-(void) openOptions:(int)idType andMessage:(NSMutableArray*)arrayData {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = arrayData;
        alert.idType = idType;
        alert.fromBenefits = YES;
        alert.delegate = self;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

-(void)getOption:(NSString*)option idState:(int)state idType:(int)idType {
    if (idType == 1) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        _stateTextField.text = option;
        [_cityTextField setUserInteractionEnabled:YES];
        [_cityTextField setAlpha:1.0];
        [_arrowImageCity setAlpha:1.0];
        _cityTextField.text = @"";
        _stateString = [NSString stringWithFormat:@"%d", state];
        [self startServiceCity:[NSString stringWithFormat:@"%d", state]];
    } else {
        _cityTextField.text = option;
        _cityString = [NSString stringWithFormat:@"%d", state];
    }
}

-(BOOL) textFieldsValidation{
    BOOL state = [self validationText:_stateTextField];
    BOOL city = [self validationText:_cityTextField];
    
    if (!state)
    {
        return NO;
    }
    
    if (!city)
    {
        return NO;
    }
    
    return YES;
}

-(BOOL)validationText:(UITextFormWhiteLine*)text {
    if ([text.text isEqualToString:@""]) {
        [UIView animateWithDuration:1.0 animations:^{
        }];
        
        [Animations viewVibrateAnimationForItem:text];
        return NO;
    }
    return YES;
}

@end

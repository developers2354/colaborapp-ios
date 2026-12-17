//
//  RateCalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 07/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "RateCalculatorViewController.h"
#import "CalculatorWSFacade.h"

@interface RateCalculatorViewController () {
    YBHud *hud;
}
@property (weak, nonatomic) IBOutlet UIView *contentMainView;
@property (weak, nonatomic) IBOutlet UIView *titleView;
@property (weak, nonatomic) IBOutlet UIButton *starButton1;
@property (weak, nonatomic) IBOutlet UIButton *starButton2;
@property (weak, nonatomic) IBOutlet UIButton *starButton3;
@property (weak, nonatomic) IBOutlet UIButton *starButton4;
@property (weak, nonatomic) IBOutlet UIButton *starbutton5;
@property (weak, nonatomic) IBOutlet UITextView *likeTextView;
@property (weak, nonatomic) IBOutlet UITextView *changeTextView;
@property (weak, nonatomic) IBOutlet UIButton *sendButton;
@property (nonatomic, assign) int saveValue;

#define ACCEPTABLE_CHARACTERS @" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789,.;:#@$%/!¡?¿()+-="

@end

@implementation RateCalculatorViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    _saveValue = 0;
    _likeTextView.delegate = self;
    _changeTextView.delegate = self;
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _likeTextView.autocorrectionType = UITextAutocorrectionTypeYes;
    _likeTextView.autocorrectionType = UITextAutocorrectionTypeNo;
    _changeTextView.autocorrectionType = UITextAutocorrectionTypeYes;
    _changeTextView.autocorrectionType = UITextAutocorrectionTypeNo;
    // Do any additional setup after loading the view from its nib.
}

   

-(void)viewDidLayoutSubviews {
    [self registerForKeyboardNotifications];
    [super viewDidLayoutSubviews];
    _sendButton.layer.cornerRadius = 5;
    _titleView.layer.cornerRadius = 3;
    _contentMainView.layer.cornerRadius = 5;
    _likeTextView.layer.cornerRadius = 5;
    _changeTextView.layer.cornerRadius = 5;
}

#pragma mark -IBAction

- (IBAction)closeAction:(id)sender {
    [delegate closeModal:NO];
}


- (IBAction)rateAction:(id)sender {
    UIButton *button = (UIButton*)sender;
    [self changeImageRating:(int)button.tag];
    [_sendButton setUserInteractionEnabled:YES];
    [_sendButton setAlpha:1.0];
}

- (IBAction)sendAction:(id)sender {
    [self connected];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

-(void)changeImageRating:(int)tag {
    switch (tag) {
        case 0:
            _saveValue = 1;
            [_starButton1 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton2 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starButton3 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starButton4 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starbutton5 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            break;
        case 1:
            _saveValue = 2;
            [_starButton1 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton2 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton3 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starButton4 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starbutton5 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            break;
        case 2:
            _saveValue = 3;
            [_starButton1 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton2 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton3 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton4 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            [_starbutton5 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            break;
        case 3:
            _saveValue = 4;
            [_starButton1 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton2 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton3 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton4 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starbutton5 setImage:[UIImage imageNamed:@"noun-star-empty-5281701"] forState:UIControlStateNormal];
            break;
        case 4:
            _saveValue = 5;
            [_starButton1 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton2 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton3 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starButton4 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            [_starbutton5 setImage:[UIImage imageNamed:@"noun-star-5281701"] forState:UIControlStateNormal];
            break;
    }
}

- (void)registerForKeyboardNotifications {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardDidShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification object:nil];
}

- (void)keyboardWillShow:(NSNotification *)notification {
    CGSize keyboardSize = [[[notification userInfo] objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    
    float newVerticalPosition = -keyboardSize.height + 40;
    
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


//DELEGADOS DE TEXTVIEW

- (void)textViewDidBeginEditing:(UITextView *)textView {
    if (textView.tag == 0) {
        [_likeTextView setTextColor:[UIColor colorNamed:@"Labels"]];
    } else {
        [_changeTextView setTextColor:[UIColor colorNamed:@"Labels"]];
    }
    if ([textView.text isEqualToString:@"Escríbenos un comentario"]) {
        textView.text = @"";
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView {
    if ([textView.text isEqualToString: @""]) {
        textView.text = @"Escríbenos un comentario";
        if (textView.tag == 0) {
            [_likeTextView setTextColor:[UIColor colorNamed:@"Text_gray_white"]];
        } else {
            [_changeTextView setTextColor:[UIColor colorNamed:@"Text_gray_white"]];
        }
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([textView isFirstResponder]) {
        if ([[[textView textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textView textInputMode] primaryLanguage]) {
            return NO;
        } else {
            
            if([text isEqualToString:@"\n"]) {
                [textView resignFirstResponder];
            } else {
                NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:ACCEPTABLE_CHARACTERS] invertedSet];
                NSString *filtered = [[text componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
                
                if ([text isEqualToString:filtered]) {
                    return textView.text.length + (text.length - range.length) <= 300;
                } else {
                    text = @"";
                    return NO;
                }
            }
        }
    }
    return NO;
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        [self ratingService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

-(void)ratingService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [CalculatorWSFacade ratingCalculatorService:idUser like:_likeTextView.text changes:_changeTextView.text rate:_saveValue successBlock:^(id data) {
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
            NSString *codeString = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"]  objectForKey:@"codigo"]];
            int code = [codeString intValue];
            [hud dismiss];
            if (code == 200) {
                NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"]  objectForKey:@"respuesta"]];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^{
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [delegate closeModal:YES];
                    });
                    [self dismissViewControllerAnimated:YES completion:nil];
                } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
                
            } else {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [delegate closeModal:NO];
                    });
                    [self dismissViewControllerAnimated:YES completion:nil];
                } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
            }
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [delegate closeModal:NO];
            });
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

@end

//
//  ReasonForRejectionViewController.m
//  KokoTemplate
//
//  Created by Sergio on 4/5/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ReasonForRejectionViewController.h"
#import "ManagerRequestWSFacade.h"
#import "RequestControlsViewController.h"

@interface ReasonForRejectionViewController () <PushNavigationDelegate> {
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UITextView *reasonForRejectionTextView;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

#define ACCEPTABLE_CHARACTERS @" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789,.;:"

@end

@implementation ReasonForRejectionViewController

//MOTIVO DE RECHAZO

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
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _reasonForRejectionTextView.delegate = self;
    if (_workerVO.CLV_CONTROL == 0) {
        _headerTitleLabel.text = @"Rechazar solicitud";
    } else {
        _headerTitleLabel.text = @"Rechazar complemento";
    }
    _reasonForRejectionTextView.text = @"Ingresa tus observaciones aquí";
    _reasonForRejectionTextView.autocorrectionType = UITextAutocorrectionTypeYes;
    _reasonForRejectionTextView.autocorrectionType = UITextAutocorrectionTypeNo;
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self registerForKeyboardNotifications];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _reasonForRejectionTextView.layer.cornerRadius = 5;
    _cancelButton.layer.cornerRadius = 5;
    _okButton.layer.cornerRadius = 5;
    [_cancelButton setBackgroundColor:[UIColor colorWithRed:(0/255.f) green:(101/255.f) blue:(178/255.f) alpha:1]];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)cancelAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)okAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        //        [self conexionViewSuccess];
        NSString *idGerente = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self sendRejection:[NSString stringWithFormat:@"%d", _workerVO.numeviajero] option:@"9" statusCode:@"5" requestCode:[NSString stringWithFormat:@"%d", _workerVO.numSolicitud] managerNumber:idGerente controlNumber:@"0" comments:_managerComments rejectComment:_reasonForRejectionTextView.text ammountAirPlane:nil ammountTravel:nil ammountLodging:nil ammountFood:nil ammountTaxi:nil ammountLaundry:nil ammountOthers:nil ammountTotal:nil typeCode:[NSString stringWithFormat:@"%d", _workerVO.CLV_CONTROL] managerCapture:nil];
    } else {
        if(![[ReachabilityManager sharedInstance] isReachable]){
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
                [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:@"-13" whitFontSize:0] animated:YES completion:nil];
        }
    }    
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Gastos de viaje gerente rechazo solicitud"];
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

// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification {
}

- (void)keyboardWasShown:(NSNotification*)aNotification {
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

//DELEGADOS DE TEXTVIEW

- (void)textViewDidBeginEditing:(UITextView *)textView {
    [_reasonForRejectionTextView setTextColor:[UIColor blackColor]];
    if ([textView.text isEqualToString:@"Ingresa tus observaciones aquí"]) {
        textView.text = @"";
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([textView isFirstResponder]) {
        if ([[[textView textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textView textInputMode] primaryLanguage]) {
            return NO;
        } else {
            
            NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:ACCEPTABLE_CHARACTERS] invertedSet];
            NSString *filtered = [[text componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
            
            if ([text isEqualToString:filtered]) {
                // Uppercase for string which you need
                textView.text = [textView.text stringByReplacingCharactersInRange:range withString:[text uppercaseString]];
                return NO;
            } else {
                text = @"";
                return NO;
            }
        }
        
    }
    return NO;
}

- (void)textViewDidEndEditing:(UITextView *)textView{
    if (textView.text.length > 5) {
        [_okButton setUserInteractionEnabled:YES];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(0/255.f) green:(101/255.f) blue:(178/255.f) alpha:1]];
    } else {
        [_okButton setUserInteractionEnabled:NO];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
    }
}

//LLAMADO DE SERVICIO PARA RECHAZO DE GASTOS DE VIAJE

-(void)sendRejection:(NSString *)employeNumber option:(NSString *)optionNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode managerNumber:(NSString *)managerNumber controlNumber:(NSString *)controlNumber comments:(NSString *)comments rejectComment:(NSString *)rejectComment ammountAirPlane:(NSString *)ammountAirPlane ammountTravel:(NSString *)ammountTravel ammountLodging:(NSString *)ammountLodging ammountFood:(NSString *)ammountFood ammountTaxi:(NSString *)ammountTaxi ammountLaundry:(NSString *)ammountLaundry ammountOthers:(NSString *)ammountOthers ammountTotal:(NSString *)ammountTotal typeCode:(NSString *)typeCode managerCapture:(NSMutableArray*)managerCapture {
    [ManagerRequestWSFacade managerAuthorization:employeNumber option:optionNumber statusCode:statusCode requestCode:requestCode managerNumber:managerNumber controlNumber:controlNumber comments:comments rejectComment:rejectComment ammountAirPlane:ammountAirPlane ammountTravel:ammountTravel ammountLodging:ammountLodging ammountFood:ammountFood ammountTaxi:ammountTaxi ammountLaundry:ammountLaundry ammountOthers:ammountOthers ammountTotal:ammountTotal typeCode:typeCode managerCapture:managerCapture successBlock:^(id data) {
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
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *message = [NSString stringWithFormat:@"%@", [result valueForKey:@"des_mensaje"]];
            dispatch_async(dispatch_get_main_queue(), ^(void) {
                AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
                [alert restartView];
                alert.newStyle = YES;
                [alert setAcceptBlock:^{[self backToList];}];
                [alert.btnAccept setTitle:@"Aceptar" forState:UIControlStateNormal];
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
                [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
                [hud dismiss];
                
            });
        }        
    } errorBlock:^(id error) {
    
    }];
}

-(void) showNormalAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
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
        [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
        [hud dismiss];
    });
}

-(void)backToList {
    RequestControlsViewController *vc = [self navigationController].viewControllers[2];
    [[self navigationController] popToViewController:vc animated:YES];
}

@end

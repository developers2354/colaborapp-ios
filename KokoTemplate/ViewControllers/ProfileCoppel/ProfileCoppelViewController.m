//
//  ProfileCoppelViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/11/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "ProfileCoppelViewController.h"
#import "ProfileVO.h"
#import "LoginViewController.h"
#import "ProfileCoppelFacade.h"
#import "AskPermissionsViewController.h"
#import "Utils.h"
#import "Reachability.h"



@interface ProfileCoppelViewController () <PushNavigationDelegate> {
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion;
}

@property (weak, nonatomic) IBOutlet UIScrollView *profileScrollView;
@property (strong, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UIImageView *profileImage;
@property (weak, nonatomic) IBOutlet UIImageView *editIconImage;

@property (weak, nonatomic) IBOutlet UILabel *userNameLabel;

@property (weak, nonatomic) IBOutlet UILabel *rfcLabel;
@property (weak, nonatomic) IBOutlet UILabel *nssLabel;
@property (weak, nonatomic) IBOutlet UILabel *curpLabel;
@property (weak, nonatomic) IBOutlet UILabel *companyNameLabel;

@property (weak, nonatomic) IBOutlet UILabel *centerLabel;
@property (weak, nonatomic) IBOutlet UILabel *jobTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *employeesDateInLabel;
@property (weak, nonatomic) IBOutlet UILabel *erhLabel;
@property (weak, nonatomic) IBOutlet UILabel *seniorityLabel;
@property (weak, nonatomic) IBOutlet UILabel *managerLabel;
@property (weak, nonatomic) IBOutlet UILabel *payrollTypeLabel;
@property (weak, nonatomic) IBOutlet UILabel *emailLabel;

@property (weak, nonatomic) IBOutlet UIView *personalDataView;
@property (weak, nonatomic) IBOutlet UIView *employeesData;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;
@property (weak, nonatomic) IBOutlet UILabel *idUserLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *erhLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *erhTextFieldHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topviewToERHConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *personalDatHeight;

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic) BOOL newImage;
@end

@implementation ProfileCoppelViewController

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
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    seccion = @"Perfil";
    if (IS_IPHONE_5) {
        UIFont *font = _rfcLabel.font;
        _rfcLabel.font = [font fontWithSize:13];
        _nssLabel.font = [font fontWithSize:13];
        _curpLabel.font = [font fontWithSize:13];
        _companyNameLabel.font = [font fontWithSize:13];
        _centerLabel.font = [font fontWithSize:13];
        _jobTitleLabel.font = [font fontWithSize:13];
        _employeesDateInLabel.font = [font fontWithSize:13];
        _erhLabel.font = [font fontWithSize:13];
        _seniorityLabel.font = [font fontWithSize:13];
        _managerLabel.font = [font fontWithSize:13];
        _payrollTypeLabel.font = [font fontWithSize:13];
        _emailLabel.font = [font fontWithSize:13];
    }
    [self connected];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height)];
    [_profileScrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height)];
    
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

-(void)viewWillDisappear:(BOOL)animated {
    if([[ReachabilityManager sharedInstance] isReachable]) {
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        AnalyticsUtils *analytics = [[AnalyticsUtils alloc] init];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        NSString *email = [NSString stringWithFormat:@"%@",[SimplePersistance GetUserInfo].email];
        NSString *name = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].nombre];
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        NSString *time;
        int number = [timeNumber intValue];
        if (number >= 60 && number < 3600) {
            int seconds = number % 60;
            int minutes = (number / 60) % 60; ;
            time = [NSString stringWithFormat:@"%dm %ds", minutes, seconds];
        } else if (number >= 3600){
            int hours = number / 3600;
            int seconds = number % 60;
            int minutes = (number / 60) % 60; ;
            time = [NSString stringWithFormat:@"%dh %dm %ds", hours, minutes, seconds];
        } else {
            time = [NSString stringWithFormat:@"%@s", timeNumber];
        }
        
        [analytics sendAnalytics:@"Metricas_ID" name:name mail:email number:idUser seccion:seccion time:time];
        [timer stopTimer];
    } 
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - IBAction
- (IBAction)backActiob:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)reloadServiceAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Perfil huellas adicionales"];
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

-(void)startData {
    //Añade la vista del contectView al scroll
    [_profileScrollView addSubview:_contentView];
    //Le da la forma redonda a la imagen de perfil
    _profileImage.clipsToBounds = YES;
    _profileImage.layer.cornerRadius = _profileImage.frame.size.width/2;
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(imageGesture:)];
    tapper.cancelsTouchesInView = NO;
    [_profileImage addGestureRecognizer:tapper];
    
    UIGestureRecognizer *tapperIcon;
    tapperIcon = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(imageGesture:)];
    tapperIcon.cancelsTouchesInView = NO;
    [_editIconImage addGestureRecognizer:tapperIcon];
    [self setData];
}

//Añade los datos del perfil y los coloca en las etiquetas correspondientes.
-(void)setData {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    _idUserLabel.text = [NSString stringWithFormat:@"%@", idUser];
    NSString *email = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
    __weak typeof(self) weakSelf = self;
    [ProfileCoppelFacade profileInfoAndLogOut:idUser mail:email option:1 so_dispositivo:[NSNumber numberWithInt:0] successBlock:^(id data) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [self->hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        }else{
            ProfileVO *profileNewVO = [[ProfileVO alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            profileNewVO = [Parser tryParseData:result[0] toObjectOfClass:[ProfileVO class]];
            _rfcLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.rfc];
            _nssLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.nss];
            _curpLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.curp];
            _companyNameLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.nombreEmpresa];
            _centerLabel.text = [NSString stringWithFormat:@"%@-%@", profileNewVO.centro, profileNewVO.nombreCentro];
            _jobTitleLabel.text = [NSString stringWithFormat:@"%@-%@", profileNewVO.puesto,profileNewVO.nombrePuesto];
            _employeesDateInLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.fechaIngreso];
            _erhLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.nombreErh];
            NSString *name = [NSString stringWithFormat:@"%@", profileNewVO.nombreColaborador];
            name = [name capitalizedString];
            _userNameLabel.text = name;
            if ([_erhLabel.text isEqualToString:@""]) {
                _erhLabelHeight.constant = 0;
                _erhTextFieldHeight.constant = 0;
                strongSelf.personalDatHeight.constant = 280;
            } else {
                UIFont *font = _erhLabel.font;
                if (IS_IPHONE_5) {
                    _erhLabel.font = [font fontWithSize:13];
                } else {
                    _erhLabel.font = [font fontWithSize:14];
                }
                _erhLabel.text = [NSString stringWithFormat:@"%d-%@", profileNewVO.erh, profileNewVO.nombreErh];
            }
            _seniorityLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.antiguedad];
            _managerLabel.text = [NSString stringWithFormat:@"%d-%@", profileNewVO.gte, profileNewVO.nombreGte];
            strongSelf.payrollTypeLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.tipoNominaDescripcion ?: @"-"];
            _emailLabel.text = [NSString stringWithFormat:@"%@", profileNewVO.correo];
            
          
         
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer startTimer];
            
            [[NSUserDefaults standardUserDefaults] synchronize];
        
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self hideErrorView];
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        //NSLog(@"%@", error);
        [hud dismiss];
    }];
    
}
-(NSString*)PathTraversalFixed:(NSString*)url{
    return  [url stringByReplacingOccurrencesOfString:@".." withString:@""];
}

#pragma mark - Profile Image Gesture

- (void)imageGesture:(UITapGestureRecognizer *) sender {
    if(![AskPermissionsViewController haveCameraPermission]) {
        AskPermissionsViewController *askPerVC = [[AskPermissionsViewController alloc] initWithNibName:@"AskPermissionsViewController" bundle:[NSBundle mainBundle]];
        askPerVC.type = PermissionTypeCamera;
        [askPerVC setSuccess:^{
            [self actionCameraAndGalery];
        }];
        [self presentViewController:askPerVC animated:YES completion:nil];
    }else{
        [self actionCameraAndGalery];
    }
}

-(void)actionCameraAndGalery{
    ActionSheets *action = [[ActionSheets alloc]init];
    action.delegate = self;
    [action showActionSheet:self];
}

#pragma mark - Alerts Protocols
-(void)optionSelectedFromAction:(ActionSheet)act {
    switch (act) {
        case ActionSheetCancel:
            //NSLog(@"Cancel");
            break;
        case ActionSheetFromLibrary:
            //NSLog(@"library");
            [self takePictureFromLibrary];
            break;
        case ActionSheetTakePicture:
            //NSLog(@"Camera");
            [self takePictureFromCamera];
        default:
            break;
    }
}
 
#pragma mark - Photo Logic
-(void)takePictureFromLibrary {
    _newImage = YES;
    UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
    imagePickerController.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    imagePickerController.delegate = self;
    [self presentViewController:imagePickerController animated:YES completion:nil];
    _profileImage.clipsToBounds = YES;
}

-(void)takePictureFromCamera {
    _newImage = YES;
    UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
    if ([UIImagePickerController isSourceTypeAvailable: UIImagePickerControllerSourceTypeCamera]) {
        imagePickerController.sourceType = UIImagePickerControllerSourceTypeCamera;
        imagePickerController.delegate = self;
        [self presentViewController:imagePickerController animated:YES completion:nil];
        _profileImage.clipsToBounds = YES;
    }
}

#pragma mark - ImagePicker Logic
-(void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    UIImage *cameraImage = [info valueForKey:UIImagePickerControllerOriginalImage];
    _profileImage.image = cameraImage;
    [picker dismissViewControllerAnimated:YES completion:nil];
    _profileImage.image = [Utils fixrotation:cameraImage];
    [self saveImage:_profileImage.image];
}

-(void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    _newImage = NO;
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)saveImage: (UIImage*)image {
    if (image != nil) {
        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,  NSUserDomainMask, YES);
        NSString *documentsDirectory = [paths objectAtIndex:0];
        NSString* path = [documentsDirectory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email]];
        NSData* data = UIImagePNGRepresentation(image);
        //[data writeToFile:[self PathTraversalFixed:path] atomically:YES];
    }
}


#pragma mark - Reachability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startData];
    }
    else {
        [self showErrorView];
    }
}

#pragma mark - Error View

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
        [_contentView setHidden:YES];
    });
}

-(void)hideErrorView {
    [_contentView setHidden:NO];
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
}

@end

//
//  LetterSendViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LetterSendViewController.h"
#import "LetterDetailViewController.h"
#import "LetterSendViewControllerWSFacade.h"
#import "letterPreviewVO.h"
#import "AlertWithTextFieldViewControllerViewController.h"
#import "EmploymentLettersMenuViewController.h"
#import "SaveAndShowPDF.h"
#import "Colaborador.h"
@import WebKit;

@interface LetterSendViewController () <UIDocumentInteractionControllerDelegate, PushNavigationDelegate> {
    YBHud *hud;
    UIDocumentInteractionController *docController;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIButton *editButton;
@property (weak, nonatomic) IBOutlet UIButton *mailButton;
@property (weak, nonatomic) IBOutlet UIButton *downloadButton;
@property (weak, nonatomic) IBOutlet UILabel *forgetLabel;
@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet WKWebView *previewWebView;
@property (strong, nonatomic) NSString *textFieldMail;
@property (strong, nonatomic) NSString *savePDFString;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewTopContraintButtons;
@property (nonatomic) BOOL alreadyDownload;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation LetterSendViewController

//ENVIO DE CARTA LABORAL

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
    _mailButton.layer.cornerRadius = 5;
    _textFieldMail = [[NSString alloc] init];
    _textFieldMail = @"";
    _savePDFString = [[NSString alloc] init];
    _savePDFString = @"";
    
    [self setData];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewDidLayoutSubviews {
    _headerTitleLabel.text= _letterName;
    [super viewDidLayoutSubviews];
    _downloadButton.layer.cornerRadius = 5;
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _previewWebView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _previewWebView.opaque = NO;
    _previewWebView.layer.shadowOffset = CGSizeMake(3, 4);
    _previewWebView.layer.shadowOpacity = 1;
    _previewWebView.layer.shadowRadius = 10;
    if (IS_IPHONE_5) {
        _viewTopContraintButtons.constant = 50;
    }
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)editAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)mailAction:(id)sender {
    [self showNewAlertWithTitle:@"Enviar" andMessage:@"La carta se enviará a" setAcceptBlock:^{[self sendLetter:sender];}];
}

- (IBAction)downloadAction:(id)sender {
    [self sendLetter:sender];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales previo de carta"];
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

//SE LLAMA AL SERVICIO DE PREVIO
-(void)setData {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LetterSendViewControllerWSFacade letterPreview:idUser letterType:_letterType options:_options optionsSon:_kinderOptions optionsEat:_optionsDataFood optionsWorkTime:_optionsDataWorkTime optionsSection:_optionsDataSection optionsHolidays:_optionsHolydayDays successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"" setAcceptBlock:^{
                 if ([errorCode isEqualToString:@"-6"]) {
                     LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }else{
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            letterPreviewVO *previewVO = [[letterPreviewVO alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            previewVO = [Parser tryParseData:result toObjectOfClass:[letterPreviewVO class]];
            NSString *body = [NSString stringWithFormat:@" <style>  @media (prefers-color-scheme: dark) {p { color: #EEEEEE; } }</style> <p style=\"text-align:right\">%@</p><p style=\"text-align:left\">%@</p><p style=\"text-align:justify\">%@</p><p style=\"text-align:justify\">%@</p><p style=\"text-align:center\">%@</p>", previewVO.encabezado1, previewVO.encabezado2, previewVO.cuerpo, previewVO.pie1, previewVO.pie2];
           
            [_previewWebView loadHTMLString:[body stringByReplacingOccurrencesOfString:@"\n" withString:@"<br/>"] baseURL:nil];
            [hud dismiss];
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}


//SE LLAMA AL SERVICIO DE ENVIO O DESCARGA DE CARTA
-(void)sendLetter:(UIButton*)button {
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *mail;
    
    if (button.tag == 1) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Descargando"];
        mail = [NSString stringWithFormat:@"%@", colaborador.email];
    } else {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Enviando"];
        mail = _textFieldMail;
    }
    [hud showInView:self.view animated:YES];
    NSString *type = [NSString stringWithFormat:@"%d", (int)button.tag];
    if (_alreadyDownload == YES) {
        [hud dismiss];
        [self savePDF:_savePDFString];
    } else {
        [LetterSendViewControllerWSFacade letterSend:idUser letterType:_letterType optionType:type mail:mail options:_options optionsSon:_kinderOptions optionsEat:_optionsDataFood optionsWorkTime:_optionsDataWorkTime optionsSection:_optionsDataSection optionsHolidays:_optionsHolydayDays successBlock:^(id data) {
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
            } else {
                NSString *message;
                if (button.tag == 2) {
                    NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    message = [NSString stringWithFormat:@"%@", [result valueForKey:@"Mensaje"]];
                    message = [message stringByReplacingOccurrencesOfString:@"Enviado correctamente.\n \t" withString:@""];
                    
                    [hud dismiss];
                    [self showNormalAlert:message selectedType:[NSString stringWithFormat:@"%d", (int)button.tag] setAcceptBlock:^{[self showPrintAlert];} andSetCancel:nil];
                } else if (button.tag == 1) {
                    [hud dismiss];
                    NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSString *pdfString = [NSString stringWithFormat:@"%@", [result valueForKey:@"pdf"]];
                    _alreadyDownload = YES;
                    _savePDFString = pdfString;
                    [self showNormalAlert:@"Carta descargada" selectedType:[NSString stringWithFormat:@"%d", (int)button.tag] setAcceptBlock:^{[self showPrintAlert:@"Recuerda imprimir tu carta a color" setAcceptBlock:^{[self savePDF:pdfString];} andSetCancel:nil];} andSetCancel:nil];
                }
            }
        } errorBlock:^(id error) {
          [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            
        }];
    }
}

-(void)showPrintAlert {
    [self showPrintAlert:@"Recuerda imprimir tu carta a color" setAcceptBlock:^{[self returnToLetterMenu];} andSetCancel:nil];
}

-(void)returnToLetterMenu {
    [SimplePersistance setBeneficiosDesdeMenu:true];
    SWRevealViewController *revealController = [self revealViewController];
    UINavigationController *navigationViewController = nil;
    EmploymentLettersMenuViewController *letter = [[EmploymentLettersMenuViewController alloc]initWithNibName:@"EmploymentLettersMenuViewController" bundle:[NSBundle mainBundle]];
    navigationViewController = [[UINavigationController alloc]initWithRootViewController:letter];
    [navigationViewController setNavigationBarHidden:YES];
    //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

-(void)getMail:(NSString *)mail {
    _textFieldMail = mail;
}

//SE CREA EL PDF DE LA DESCARGA
-(void)savePDF:(NSString*)pdfString {
    SaveAndShowPDF *open = [[SaveAndShowPDF alloc] init];
    docController = [UIDocumentInteractionController interactionControllerWithURL:[NSURL fileURLWithPath:[open showShareFile:pdfString pdfName:_letterName]]];
    docController.delegate = self;
    [docController presentOpenInMenuFromRect:self.navigationController.view.frame inView:self.navigationController.view animated:YES];

}

-(void)documentInteractionControllerDidDismissOpenInMenu:(UIDocumentInteractionController *)controller {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self returnToLetterMenu];
    });
}

#pragma mark - Show Alert TextField

-(void) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message setAcceptBlock:(void(^)(void))accept{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertWithTextFieldViewControllerViewController *alert = [[AlertWithTextFieldViewControllerViewController alloc] initWithNibName:@"AlertWithTextFieldViewControllerViewController" bundle:[NSBundle mainBundle]];
        
        alert.delegate = self;
        [alert setOkButton:accept];
        
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert.alertAceptButton setTitle:@"Aceptar" forState:UIControlStateNormal];
        alert.alertTitleLabel.text = title;
        alert.alertMessageLabel.text = message;
    });
}

#pragma mark - Show Alert

-(void) showNormalAlert:(NSString*)message selectedType:(NSString*)type setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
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
 
        alert.lblMessage.text = message;
        if ([type isEqualToString:@"1"]) {
            [alert titleHidden];
            [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
        } else if ([type isEqualToString:@"2"]) {
            alert.lblTitle.text = @"Enviado Correctamente";
            UIFont *fontTitle = alert.lblTitle.font;
            alert.lblTitle.font = [fontTitle fontWithSize:16];
            alert.lblMessageHeightCheck.constant = 91;
            alert.lblMessageTobtnOk.constant = 20;
            alert.lblTitleTolblMessage.constant = -5;
            [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
            UIFont *font = alert.lblMessage.font;
            alert.lblMessage.font = [font fontWithSize:12];
        }
        [hud dismiss];
    });
}

#pragma mark - Show Print Alert

-(void) showPrintAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertViewController *alertPrint = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint setCancelBlock:cancel];
        alertPrint.newStyle = YES;
        alertPrint.lblTitle.text = @"Atención";
        alertPrint.lblMessage.text = message;
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint buttonCancelHidden];
        [alertPrint imageHidden];
        [hud dismiss];
        
    });
}

@end

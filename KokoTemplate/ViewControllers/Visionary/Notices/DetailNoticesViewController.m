//
//  DetailNoticesViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "DetailNoticesViewController.h"
#import "DetailNoticesVO.h"
#import "NoticesWSFacade.h"


@interface DetailNoticesViewController () <PushNavigationDelegate> {
   YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
    UIDocumentInteractionController *docController;
    NSString *seccion ;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIImageView *previewImage;
@property (weak, nonatomic) IBOutlet UILabel *titleNoticeLabel;
@property (weak, nonatomic) IBOutlet UITextView *contentNoticeTextView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;


@end

@implementation DetailNoticesViewController
@synthesize noticeVO;

NSString *ligaPdf;

- (void)viewDidLoad {
    //SE HACE EL LLAMADO AL SERVICIO DE DETALLE DE COMUNICADOS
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
    // Do any additional setup after loading the view.
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _contentNoticeTextView.delegate = self;
    [self connected];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - IBActions
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu && [_accessOption isEqualToString:@"2"]) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
   [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comunicados detalle"];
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

#pragma mark - Reachability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        int number = [SimplePersistance GetUserInfo].cliente;
        [self requestsNoticeDetailService:number option:2 detail_id:[NSString stringWithFormat:@"%d",noticeVO.idu_avisos] access:_accessOption];
    } else {
      [hud dismiss];
      [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
         [self.navigationController popViewControllerAnimated:YES];
      } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - Service
//LLAMADO A SERVICIO

-(void)requestsNoticeDetailService:(int)number option:(int)clv_option detail_id:(NSString*)detail_id access:(NSString *)access {
  [NoticesWSFacade noticesRequestsByEmployee:number option:clv_option detail_id:detail_id access:access successBlock:^(id data) {
    BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([responseData.status isEqualToString:@"ERROR"]) {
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
    }else{
      NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
      FIRStorage *storage = [FIRStorage storage];
      FIRStorageReference *storageRef = [storage reference];
      DetailNoticesVO *noticesDetailVO = [[DetailNoticesVO alloc] init];
      noticesDetailVO  = [Parser tryParseData:result toObjectOfClass:[DetailNoticesVO class]];
        BOOL startsWithHttps = [noticesDetailVO.img_avisoPreview hasPrefix:@"https://"];
        if (startsWithHttps) {
            NSLog(@"La URL comienza con https");
            NSString* webStringURL = [noticesDetailVO.img_avisoPreview stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
            [_previewImage sd_setImageWithURL:[NSURL URLWithString:webStringURL]];
        } else {
            NSLog(@"La URL no comienza con https");
           
            FIRStorageReference *fileRef = [storageRef child:noticesDetailVO.img_avisoPreview];

            [fileRef downloadURLWithCompletion:^(NSURL *URL, NSError *error) {
                  if (error != nil) {
                      NSLog(@"Error al descargar el archivo: %@", error);
                  } else {
                      [_previewImage sd_setImageWithURL:URL];
                  }
              }];
        }
        if([self isValidString:noticesDetailVO.url_pdf]){
            FIRStorageReference *fileRef = [storageRef child:noticesDetailVO.url_pdf];
            [fileRef downloadURLWithCompletion:^(NSURL *URL, NSError *error) {
                if (error != nil) {
                    // Maneja el error
                    NSLog(@"Error al obtener la URL: %@", error);
                    [self continueShow:noticesDetailVO];
                } else {
                    noticesDetailVO.des_contenido = [noticesDetailVO.des_contenido stringByReplacingOccurrencesOfString:@"#PDF" withString:URL.absoluteString];
                    NSLog(@"URL de descarga: %@", URL.absoluteString);
                    [self continueShow:noticesDetailVO];
                }
            }];
        }else{
            [self continueShow:noticesDetailVO];
        }
  
    }
  } errorBlock:^(id error) {
      [self->hud dismiss];
      [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
         [self.navigationController popViewControllerAnimated:YES];
      } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
  }];
}

- (void)continueShow:(DetailNoticesVO *)noticesDetailVO{
    _titleNoticeLabel.text = noticesDetailVO.des_titulo;
      UIFont *fontSizeMessage = _contentNoticeTextView.font;
      NSString *styleString= [noticesDetailVO.des_contenido stringByAppendingString:[NSString stringWithFormat:@"<style>body{font-family: '%@'; font-size:%fpx;}</style>",fontSizeMessage.fontName, fontSizeMessage.pointSize]];
    NSMutableAttributedString * attrStr = [[NSMutableAttributedString alloc] initWithData:[styleString dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
    _contentNoticeTextView.attributedText = attrStr;
    _contentNoticeTextView.textColor = [Colors coppelLabelBackGround];
    _contentNoticeTextView.delegate = self;
      
      if ([_accessOption isEqualToString:@"2"]) {
          GeneralTimer *timer = [[GeneralTimer alloc] init];
          [timer startTimer];
          seccion = @"19";
          [[NSUserDefaults standardUserDefaults] synchronize];
      }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
      [hud dismiss];
    });
    
}

- (BOOL)isValidString:(NSString *)url_pdf{
    NSString *lowercaseString = [url_pdf lowercaseString];
    if (url_pdf == nil || [lowercaseString isEqualToString:@""]) {
        return NO;
    }
    if ([lowercaseString isEqualToString:@"n/a"]) {
        return NO;
    }
    return YES;
}
- (void)textViewDidChangeSelection:(UITextView *)textView {
    if(!NSEqualRanges(textView.selectedRange, NSMakeRange(0, 0))) {
        textView.selectedRange = NSMakeRange(0, 0);
    }
}

@end

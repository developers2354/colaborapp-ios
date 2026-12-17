//
//  StayHomeDetailViewController.m
//  KokoTemplate
//
//  Created by Sergio on 23/04/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "StayHomeDetailViewController.h"
#import "StayHomeWSFacade.h"
#import "DetailVisionaryVO.h"
#import "YTVimeoExtractor.h"
@import AVFoundation;
@import AVKit;

@interface StayHomeDetailViewController () <PushNavigationDelegate> {
    YBHud *hud;
    DetailVisionaryVO *detailVO;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion ;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UILabel *titleVideoLabel;
@property (weak, nonatomic) IBOutlet UIImageView *playImage;
@property (weak, nonatomic) IBOutlet UIImageView *previewImage;
@property (weak, nonatomic) IBOutlet UIButton *playAction;
@property (weak, nonatomic) IBOutlet UILabel *descriptionVideoLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;
@property (weak, nonatomic) IBOutlet UIButton *likeButton;
@property (weak, nonatomic) IBOutlet UIButton *dislikeButton;
@property (weak, nonatomic) IBOutlet UILabel *viewLabel;
@property (weak, nonatomic) IBOutlet UILabel *fullDescriptionLabel;
@property (weak, nonatomic) IBOutlet UIButton *moreButton;
@property (weak, nonatomic) IBOutlet UIView *viewContainerViews;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScrollView;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (assign) int pressLike;
@property (nonatomic) AVPlayer *player;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation StayHomeDetailViewController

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
    seccion = @"17";
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    _pressLike = 0;
    //SE MUESTRA LA IMAGEN DEL PREVIO DEL VIDEO
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        detailVO = [[DetailVisionaryVO alloc] init];
        _viewContainerViews.layer.cornerRadius = 10;
        NSString *urlString = [NSString stringWithFormat:@"%@", _visionaryVO.img_videoPreview];
        NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
        NSURL *url = [NSURL URLWithString:webStringURL];
        [_previewImage sd_setImageWithURL:url placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
            if (error) {
                //NSLog(@"%@", error.localizedDescription);
            } else {
                
            }
        }];
    
        _player = [[AVPlayer alloc] init];
        //SE LLAMA AL SERVICIO DE DETALLE DEL VIDEO
        [self connected];
    }

    -(void)viewDidLayoutSubviews {
        [super viewDidLayoutSubviews];
        _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
        _headerView.layer.shadowOffset = CGSizeMake(1, 2);
        _headerView.layer.shadowOpacity = 0.5;
        _headerView.layer.shadowRadius = 5;
        if (IS_IPHONE_5) {
            [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height + _fullDescriptionLabel.frame.size.height - 150)];
        } else if (IS_IPHONE_XR){
            [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height + (_fullDescriptionLabel.frame.size.height-350))];
        } else if (IS_IPHONE_6){
            [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height + (_fullDescriptionLabel.frame.size.height-160))];
        } else {
            [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height + (_fullDescriptionLabel.frame.size.height-200))];
        }
    }


    #pragma mark - IBActions
    //ACCIONES DE BOTONES

    - (IBAction)backAction:(id)sender {
        CMTime t1 = _player.currentItem.duration;
        CMTime t2 = [_player currentTime];
        float playerTimer = CMTimeGetSeconds(t2);
        float totalTime = CMTimeGetSeconds(t1);
        NSString *check = [NSString stringWithFormat:@"%f", playerTimer];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        if (!([check isEqualToString:@"(null)"] || [check isEqualToString:@"nan"])) {
            if (playerTimer != totalTime) {
                [self serviceParams:idUser option:@"3" iduVideo:detailVO.idu_videos type:@"2" access:nil value:nil];
            } else {
                if ([_replayOption isEqualToString:@"1"]) {
                    _replayOption = @"4";
                } else {
                    _replayOption = @"1";
                }
                [self serviceParams:idUser option:@"3" iduVideo:detailVO.idu_videos type:_replayOption access:nil value:nil];
            }
        } else {
            [self serviceParams:idUser option:@"3" iduVideo:detailVO.idu_videos type:@"3" access:nil value:nil];
        }
        _player = nil;
        UserVO *user = [SimplePersistance GetUserInfo];
        if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu && [_accessOption isEqualToString:@"2"]) {
            NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
            
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
        }
        [self.navigationController popViewControllerAnimated:YES];
    }

    - (IBAction)PlayAction:(id)sender {
        [self setURLAndPlay];
    }

    - (IBAction)likeAction:(id)sender {
        //OPCION PARA ABRIR LAS OPCIONES DE LIKE
        _pressLike = 1;
        [self openOptionsLikeDisLike:0];
//        [self serviceParams:idUser option:@"3" iduVideo:_visionaryVO.idu_videos type:@"5" access:nil];
    }

    - (IBAction)disLikeAction:(id)sender {
        //OPCION PARA ABRIR LAS OPCIONES DE DISLIKE
        _pressLike = 2;
        [self openOptionsLikeDisLike:1];
    }

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Videos detalle"];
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

    #pragma mark - Services

    - (void)connected {
        //SE REVISA CONEXION A INTERNET
        Reachability *reach = [Reachability reachabilityForInternetConnection];
        
        if ([reach currentReachabilityStatus]) {
            NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
            [self serviceParams:idUser option:@"2" iduVideo:_visionaryVO.idu_videos type:nil access:_accessOption value:nil];
        } else {
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
                 [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
        }
    }

    //LLAMADO AL SERVICIO
    -(void)serviceParams:(NSString*)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value {
        [StayHomeWSFacade videoServices:(NSString *)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value successBlock:^(id data) {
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
                if ([type intValue] > 0 && type != nil) {
                    //NSLog(@"LIKE/DISLIKE/VIDEOPLAY");
                } else {
                    NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    detailVO = [Parser tryParseData:result toObjectOfClass:[DetailVisionaryVO class]];
                    _descriptionVideoLabel.text = [NSString stringWithFormat:@"%@", detailVO.des_titulo];
                    [_descriptionVideoLabel setHidden:NO];
                    _dateLabel.text = [NSString stringWithFormat:@"%@", detailVO.fec_video];
                    [_dateLabel setHidden:NO];
                    _viewLabel.text = [NSString stringWithFormat:@"%d vistas", detailVO.num_vistas];
                    [_viewLabel setHidden:NO];
                    _fullDescriptionLabel.text = [NSString stringWithFormat:@"%@", detailVO.des_contenido];
                    if (detailVO.clv_tipolog == 5 || detailVO.clv_tipolog == 6) {
                    } else {
                        NSMutableArray *optLike = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"opc_like"];
                        NSMutableArray *optDisLike = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"opc_dislike"];
                        if (optLike.count > 0) {
                            NSMutableArray *optionsLike = [[NSMutableArray alloc] init];
                            for(int i=0;i<optLike.count;i++) {
                                LikeDesLikeVO *likeList = [[LikeDesLikeVO alloc] init];
                                likeList = [Parser tryParseData:optLike[i] toObjectOfClass:[LikeDesLikeVO class]];
                                [optionsLike addObject:likeList];
                            }
                            detailVO.opc_like = optionsLike;
                        } else {
                            [_likeButton setUserInteractionEnabled:NO];
                        }
                        if (optDisLike.count > 0) {
                            NSMutableArray *optionsDisLike = [[NSMutableArray alloc] init];
                            for(int i=0;i<optDisLike.count;i++) {
                                LikeDesLikeVO *disLikeList = [[LikeDesLikeVO alloc] init];
                                disLikeList = [Parser tryParseData:optDisLike[i] toObjectOfClass:[LikeDesLikeVO class]];
                                [optionsDisLike addObject:disLikeList];
                            }
                            detailVO.opc_dislike = optionsDisLike;
                        } else {
                            [_dislikeButton setUserInteractionEnabled:NO];
                        }
                    }
                    [self.view setNeedsLayout];
                    [self.view layoutIfNeeded];
                    [_fullDescriptionLabel setHidden:NO];
                    if (detailVO.clv_tipolog == 5) {
                        [_likeButton setImage:[UIImage imageNamed:@"ic_blue_like"] forState:UIControlStateNormal];
                        [_likeButton setUserInteractionEnabled:NO];
                        [_dislikeButton setUserInteractionEnabled:NO];
                    } else if (detailVO.clv_tipolog == 6) {
                        [_dislikeButton setImage:[UIImage imageNamed:@"ic_red_dislike"] forState:UIControlStateNormal];
                        [_likeButton setUserInteractionEnabled:NO];
                        [_dislikeButton setUserInteractionEnabled:NO];
                    }
                    [_likeButton setHidden:NO];
                    [_dislikeButton setHidden:NO];
                    
                    if ([_accessOption isEqualToString:@"2"]) {
                        GeneralTimer *timer = [[GeneralTimer alloc] init];
                        [timer startTimer];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                    }
                    
                }
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                });
            }
        } errorBlock:^(id error) {
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
                [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        }];
    }

    //SE HACE EL LLAMADO A VIMEO
-(void)setURLAndPlay {
   /* [[YTVimeoExtractor sharedExtractor]fetchVideoWithVimeoURL:[NSString stringWithFormat:@"%@",detailVO.url_videoPreview] withReferer:nil completionHandler:^(YTVimeoVideo * _Nullable video, NSError * _Nullable error) {*/
        NSString*  video = detailVO.url_videoPreview;
        if (video) {
            NSURL *highQualityURL = [NSURL URLWithString:video];
            _player = [AVPlayer playerWithURL: highQualityURL];
            // create a player view controller
            AVPlayerViewController *controller = [[AVPlayerViewController alloc] init];
            [self presentViewController:controller animated:YES completion:nil];
            controller.player = _player;
            [_player play];
        }else{
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        }
   // }];
    
}

//SE MANDA ABRIR LA PANTALLA DE OPCIONES DE LIKE O DISLIKE
-(void)openOptionsLikeDisLike:(int)value {
    OptLikeDisLikeViewController *navigation = [[OptLikeDisLikeViewController alloc]initWithNibName:@"OptLikeDisLikeViewController" bundle:[NSBundle mainBundle]];
    navigation.delegate = self;
    navigation.moduleName = @"Videos";
    if (value == 0) {
        navigation.likeDisLikeVO = detailVO.opc_like;
        navigation.titleName = detailVO.des_like;
        navigation.imageName = @"like.png";
    } else {
        navigation.likeDisLikeVO = detailVO.opc_dislike;
        navigation.titleName = detailVO.des_dislike;
        navigation.imageName = @"dislike.png";
    }
    [self.navigationController pushViewController:navigation animated:YES];
}

//DELEGADO DE OPCIONES DE LIKE O DISLIKE
- (void)sendLike:(NSString *)value {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    if (_pressLike == 1) {
        [_likeButton setImage:[UIImage imageNamed:@"ic_blue_like"] forState:UIControlStateNormal];
        [self serviceParams:idUser option:@"3" iduVideo:_visionaryVO.idu_videos type:@"5" access:nil value:value];
    } else if (_pressLike == 2){
        [_dislikeButton setImage:[UIImage imageNamed:@"ic_red_dislike"] forState:UIControlStateNormal];
        [self serviceParams:idUser option:@"3" iduVideo:_visionaryVO.idu_videos type:@"6" access:nil value:value];
    }
    [_likeButton setUserInteractionEnabled:NO];
    [_dislikeButton setUserInteractionEnabled:NO];
}

@end

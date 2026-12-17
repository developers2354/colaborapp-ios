//
//  DashboardViewController.m
//  KokoTemplate
//
//  Created by Erick on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "DashboardViewController.h"
#import "ProfileCoppelFacade.h"
#import "ProfileVO.h"
#import "DashboardWSFacade.h"
#import "AppDelegate.h"
#import "LoansSavingFoundViewController.h"
#import "EmploymentLettersMenuViewController.h"
#import "BenefitsMainViewController.h"
#import "GastosDeViajeViewController.h"
#import "ManagerRequestWSFacade.h"
#import "DashboardHolidayModuleViewController.h"
#import "WorkerHolidayDashboardViewController.h"
#import "WorkerHolidayWS.h"
#import "ManagerHolidaysWS.h"
#import "DashboardHolidayModuleViewController.h"
#import "BadgesVO.h"
#import "CarouselVO.h"
#import "NoticesVO.h"
#import "DetailNoticesViewController.h"
#import "VisionaryVO.h"
#import "DetailVisionaryViewController.h"
#import "StayHomeViewController.h"
#import "QRCodeReaderViewController.h"
#import "QRCodeReader.h"
#import "QRWSFacade.h"
#import "VisionaryViewController.h"
#import "StayHomeDetailViewController.h"
#import "NoticesViewController.h"
#import "WelcomeCalculatorViewController.h"
#import "KokoTemplate-Swift.h"
#import "ConvencionVO.h"
#import "ConvencionesControlViewViewController.h"

//El valor scrhollHeight cambiara dependiendo del tamaño del scroll
#define scrhollHeight ((int)945)

@interface DashboardViewController()<PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    NSMutableArray<UserServiceVM*> *servicesArray;
    PollsCheck *pollCheck;
    AppDelegate *appDel;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
}

@property (weak, nonatomic) IBOutlet UILabel *lblTitleHeader;

@property (weak, nonatomic) IBOutlet UIButton *imgProfile;
@property (weak, nonatomic) IBOutlet UIImageView *pullNotifyImage;

@property (weak, nonatomic) IBOutlet UIButton *btnMenu;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;

@property (weak, nonatomic) IBOutlet UIScrollView *scrollViewBanner;
@property (weak, nonatomic) IBOutlet UIPageControl *pageControl;

@property (weak, nonatomic) IBOutlet UIView *viewMessge;
@property (weak, nonatomic) IBOutlet UIImageView *imgMessage;
@property (weak, nonatomic) IBOutlet UILabel *lblMessage;
@property (weak, nonatomic) IBOutlet UIView *viewContent;
@property (weak, nonatomic) IBOutlet UIImageView *imgContent;
@property (weak, nonatomic) IBOutlet UILabel *lblContent;

@property (weak, nonatomic) IBOutlet UIView *viewImgMessage;
@property (weak, nonatomic) IBOutlet UIView *viewImgContent;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topToViewContent;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewBannerToViewContent;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewContentHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewContentToViewMessage;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewMessageHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewMessageToLower;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *scrollBottonConstraint;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;

@property (nonatomic, assign) BOOL check;
@property (nonatomic) UserVO *userVO;
@property (nonatomic, strong) UserVM *vmUser;
@property (assign, nonatomic) NSInteger actualPage;
@property UITapGestureRecognizer *tapper;
@property (nonatomic, assign) BOOL isViewDidLoad;
@property (nonatomic, assign) BOOL checkMenu;

@property (strong,nonatomic)  BadgesVO *badgesVO;
@property (strong,nonatomic)  ConvencionVO *convencionVO;
@property (strong, nonatomic) NSMutableArray *carouselItems;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation DashboardViewController{
    int numeroEmpleado;
    NSString *emailEmpleado;
    NSUserDefaults *defaults;
    NSString *uuid;
}

@synthesize servicesCollection;

#pragma mark - View Did Load

- (void)viewDidLoad {
    [super viewDidLoad];
    UIRefreshControl *refreshControl = [[UIRefreshControl alloc] init];
    [refreshControl addTarget:self action:@selector(refreshData:) forControlEvents:UIControlEventValueChanged];
    self.scrollView.refreshControl = refreshControl;
    // Do any additional setup after loading the view from its nib.
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    [[NSUserDefaults standardUserDefaults] setObject:@"Home" forKey:@"seccion"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    _actualPage = 0;
    _scrollViewBanner.delegate = self;
    servicesCollection.dragDelegate = self;
    servicesCollection.dropDelegate = self;
    servicesCollection.dragInteractionEnabled = YES;
    [_scrollView setScrollEnabled:YES];
 

    _tapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    
    [_tapper setNumberOfTouchesRequired:1];
    _tapper.cancelsTouchesInView = NO;
    [_scrollViewBanner addGestureRecognizer:_tapper];
    _carouselItems = [[NSMutableArray alloc]init];
    
    servicesCollection.delegate = self;
    servicesCollection.dataSource = self;
    //CONFIGURACIÓN DASHBOARD EN REALM
    [servicesCollection registerNib:[UINib nibWithNibName:@"DashboardCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"DashboardCell"];
    UserVO *user = [SimplePersistance GetUserInfo];
    servicesArray = [[NSMutableArray alloc]initWithArray:[RealmInitialConfig byUser:user]];
    _badgesVO = [[BadgesVO alloc] init];
    _convencionVO = [[ConvencionVO alloc] init];
    [_pullNotifyImage setHidden:YES];
    pollCheck = [[PollsCheck alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    if (servicesArray.count <= 9) {
        _scrollBottonConstraint.constant = 435;
    } else if (servicesArray.count <= 12) {
        _scrollBottonConstraint.constant = 600;
    } else if (servicesArray.count <= 20) {
        _scrollBottonConstraint.constant = 935;
    }
     
     defaults       = [NSUserDefaults standardUserDefaults];
     numeroEmpleado = [SimplePersistance GetUserInfo].cliente;
     emailEmpleado  = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
     uuid           = [[NSString alloc] initWithString:[[[UIDevice currentDevice] identifierForVendor] UUIDString]];
   

    NSInteger empresa = [SimplePersistance GetUserInfo].empresa;
    ConfigManager *manager = [ConfigManager shared];
    NSNumber *companyID = [NSNumber numberWithLong:empresa];
    manager.userCompanyID = companyID;
    [[GafetePrefetcher shared] prefetchGafeteImages];
}

#pragma mark - View Will Appear

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    [self setData];
    //SE HACE EL LLAMADO AL SERVICIO DEL HOME
    if ([self checkRecheability]) {
       int number = [SimplePersistance GetUserInfo].cliente;
        [_carouselItems removeAllObjects];
      [self requestsVisionariesService:number option:1];
    } else {
        [hud dismiss];
    }
  
    _check = _checkFromMenu;
    if (_pushPolls == TRUE) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self showPolls];
        });
    }
}

#pragma mark - View Will Disappear

-(void)viewWillDisappear:(BOOL)animated {
    app.delegateForNavigation = nil;
    _checkFromMenu = NO;
}

#pragma mark - Set Dummy Data On Scroll Banner
- (void)refreshData:(UIRefreshControl *)sender {
    // Aquí va la lógica para recargar los datos
    // Por ejemplo, hacer una solicitud de red o actualizar el contenido del scrollView
    if ([self checkRecheability]) {
        [hud showInView:self.view animated:YES];
        int number = [SimplePersistance GetUserInfo].cliente;
        [_carouselItems removeAllObjects];
      [self requestsVisionariesService:number option:1];
    } else {
        [hud dismiss];
    }
    [sender endRefreshing];
}
-(void) setDummyDataOnScroll{
    _scrollViewBanner.alwaysBounceVertical = NO;
    _scrollViewBanner.alwaysBounceHorizontal = YES;
    _scrollViewBanner.pagingEnabled = YES;
    _pageControl.numberOfPages = _carouselItems.count;
    [[FIRAuth auth] signInAnonymouslyWithCompletion:^(FIRAuthDataResult * _Nullable authResult, NSError * _Nullable error) {
           if (error != nil) {
               // Manejar el error
               NSLog(@"Error al autenticar de forma anónima: %@", error);
               return;
           }
        FIRStorageReference *storageRef = [[FIRStorage storage] reference];
        for(int i = 0;i<self->_pageControl.numberOfPages; i++) {
          UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(_scrollViewBanner.frame.size.width*i, 0, _scrollViewBanner.frame.size.width, _scrollViewBanner.frame.size.height)];
            CarouselVO  *carouselVO = self->_carouselItems[i];
            BOOL startsWithHttps = [carouselVO.img_caratula hasPrefix:@"https://"];
            if (startsWithHttps) {
                NSString* webStringURL = [carouselVO.img_caratula stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
                [imageView sd_setImageWithURL:[NSURL URLWithString:webStringURL]];
                [self->_scrollViewBanner addSubview:imageView];
            }else{
                // Obtener una referencia al archivo
                FIRStorageReference *fileRef = [storageRef child:carouselVO.img_caratula];
                [fileRef dataWithMaxSize:5 * 1024 * 1024 completion:^(NSData *data, NSError *error) {
                    if (error != nil) {
                        // Manejar errores
                        NSLog(@"Error al descargar el archivo: %@", error);
                    } else {
                        // Data is ready
                        UIImage *image = [UIImage imageWithData:data];
                        imageView.image = image;
                        [_scrollViewBanner addSubview:imageView];
                    }
                }];
            }
        }
        [_scrollViewBanner setContentSize:CGSizeMake(_scrollViewBanner.frame.size.width*_pageControl.numberOfPages, _scrollViewBanner.frame.size.height)];
  
       }];
    
    
    
}

#pragma mark - Set Info Banner

-(void) setInfoBanner{

}

#pragma mark  Set data

-(void)setData{
    
    _userVO = [[UserVO alloc] init];
    revealController = [self revealViewController];
    if (revealController) {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        [_btnMenu addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
    }
    
    UIGestureRecognizer *gestureMessage = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectViewMessage:)];
    [_viewMessge addGestureRecognizer:gestureMessage];
    [Styles setBorderForHome:_viewImgMessage];
    [Styles setBorderAndShadow:_viewMessge];
    
    UITapGestureRecognizer *gestureContent = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectViewContent:)];
    [gestureContent setNumberOfTapsRequired:1];
    [_viewContent addGestureRecognizer:gestureContent];
    [Styles setBorderForHome:_viewImgContent];
    [Styles setBorderAndShadow:_viewContent];
    
    UserVO *userVO = [SimplePersistance GetUserInfo];
    
    if(userVO.imageData != nil && ![userVO.imageData isEqual:[[NSData alloc]init]])
        [_imgProfile setImage:[UIImage imageWithData:userVO.imageData] forState:UIControlStateNormal];
}

#pragma mark - View Did Layout Subviews

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setDummyDataOnScroll];
 
}

#pragma mark - Views actions

-(void)selectViewMessage:(UIGestureRecognizer*)gestureRecognizer {
    //NSLog(@"Message");
}

-(void)selectViewContent:(UIGestureRecognizer*)gestureRecognizer {
    //NSLog(@"Contenido");
}

#pragma mark - Polls Action and Delegate Functions
//SE ABRE EL MODULO DE ENCUESTAS

-(IBAction)selectImageProfile:(id)sender {
    [_imgProfile setUserInteractionEnabled:NO];
    [self showPolls];
}
-(void)showPolls {
    if (![getStuff checkSectionValidation:@"Encuestas"]) {
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_ENCUESTAS"]];
         if ([checkModule containsString:@"YES"]) {
             [_imgProfile setUserInteractionEnabled:YES];
           [self presentViewController:[Alerts alertForInactiveModule:9] animated:YES completion:nil];
         } else {
            if ([pollCheck checkPolls]) {
              UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
              PollsViewController *vc = (PollsViewController *)[main instantiateViewControllerWithIdentifier:@"pollTypeOneController"];
              vc.modalPresentationStyle = UIModalPresentationFullScreen;
              vc.modalPresentationStyle = UIModalPresentationCustom;
              vc.delegate = self;
              [_imgProfile setUserInteractionEnabled:YES];
              [self presentViewController:vc animated:YES completion:nil];
            }else{
              [_imgProfile setUserInteractionEnabled:YES];
              [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"No hay encuestas nuevas" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
           }
         }
    }
}

- (void)changePollUI {
    [_pullNotifyImage setHidden:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Dashboard"];
}

-(void)dissmissModal {
    action.delegate = self;
    [action checkChat];
    [self dismissViewControllerAnimated:YES completion:nil];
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

#pragma mark - Scroll Banner Single Tap

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
  if (_carouselItems.count > 0) {
     NSString *checkModuleVisionarios = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VISIONARIOS"]];
     NSString *checkModuleComunicados = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COMUNICADOS"]];
    NSString *checkModuleStayHome = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_STAYHOME"]];
     CarouselVO  *carouselItem = _carouselItems[_actualPage];
     if(carouselItem.clv_visionarios == 1) {
         if ([checkModuleComunicados isEqualToString:@"NO"]) {
             NoticesVO *notices = [[NoticesVO alloc]init];
             notices.idu_avisos = carouselItem.idu_videos;
             UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
             DetailNoticesViewController *detailNotices = [main instantiateViewControllerWithIdentifier:@"descriptionComunicateController"];
             detailNotices.noticeVO = notices;
             detailNotices.accessOption = @"2";
             [self.navigationController pushViewController:detailNotices animated:YES];
         }
     }else if(carouselItem.clv_visionarios == 2) {
         if ([checkModuleVisionarios isEqualToString:@"NO"]) {
             VisionaryVO *visionary = [[VisionaryVO alloc]init];
             visionary.idu_videos = [NSString stringWithFormat:@"%d",carouselItem.idu_videos];
             visionary.img_videoPreview = carouselItem.img_caratula;
             UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
             DetailVisionaryViewController *navigation = [main instantiateViewControllerWithIdentifier:@"detailsVisionaryController"];
             navigation.visionaryVO = visionary;
             navigation.accessOption = @"2";
             [self.navigationController pushViewController:navigation animated:YES];
         }
     }else if(carouselItem.clv_visionarios == 3) {
         if ([checkModuleStayHome isEqualToString:@"NO"]) {
             VisionaryVO *visionary = [[VisionaryVO alloc]init];
             visionary.idu_videos = [NSString stringWithFormat:@"%d",carouselItem.idu_videos];
             visionary.img_videoPreview = carouselItem.img_caratula;
             UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
             StayHomeDetailViewController *navigation = [main instantiateViewControllerWithIdentifier:@"detailsStayHomeController"];
             navigation.accessOption = @"2";
             navigation.visionaryVO = visionary;
             [self.navigationController pushViewController:navigation animated:YES];
         }
     } else if(carouselItem.clv_visionarios == 4) {
         if (carouselItem.url_link != nil && ![carouselItem.url_link isEqual:@""] && ![carouselItem.url_link isEqual:@"N/A"]) {
             [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", carouselItem.url_link]] options:@{} completionHandler:^(BOOL success) {}];
         }
     }
  }
}

#pragma mark - Scroll Banner Delegate

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGFloat pageWidth = scrollView.bounds.size.width;
    NSInteger pageNumber = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth) + 1;
    _pageControl.currentPage = pageNumber;
    
    if (_pageControl.currentPage != 0) {
        _actualPage = _pageControl.currentPage;
    } else {
        _actualPage = 0;
    }
}

#pragma mark - Change Screen Scroll Banner

-(IBAction)changeScreen:(id)sender {
    [_scrollViewBanner scrollRectToVisible:CGRectMake(_scrollViewBanner.frame.size.width*_pageControl.currentPage, _scrollViewBanner.frame.origin.y, _scrollViewBanner.frame.size.width, _scrollViewBanner.frame.size.height) animated:YES];
}

#pragma mark Push Navigation Delegate
-(void)openNavigation:(AlertMessageVO *)alert {
    [URLValidator openUrl:alert fromViewController:self];
}

-(void)updatePush {
    [servicesCollection reloadData];
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

#pragma mark Menu SWRevealViewController Delegate
- (void)revealController:(SWRevealViewController *)revealController didMoveToPosition:(FrontViewPosition)position {
    if (_check != YES) {
        [_viewContent setUserInteractionEnabled:NO];
        [_scrollViewBanner setScrollEnabled:NO];
        [_tapper setEnabled:NO];
        _check = YES;
    }else{
        [_viewContent setUserInteractionEnabled:YES];
        [_scrollViewBanner setScrollEnabled:YES];
        [_tapper setEnabled:YES];
        _check = NO;
    }
}

#pragma mark - CollectionView Delegate
//CONFIGURACIÓN DE CELDAS DE MODULOS

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return servicesArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString* cellIdentifier = @"DashboardCell";
    DashboardCollectionViewCell * cell = [servicesCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    [cell Configure:[servicesArray objectAtIndex: indexPath.row]];
    [Styles setLabelDashboardCell:cell.lblTitle];
    UserServiceVM* gastosDeViaje = [[UserServiceVM alloc] init];
    gastosDeViaje = servicesArray[indexPath.row];
    if([gastosDeViaje.identyfier isEqualToString:@"5"]) {
        if(_badgesVO.num_noVistosVideos != 0){
            cell.img_globito.hidden = NO;
            cell.lbl_not.hidden = NO;
          cell.lbl_not.text = [NSString stringWithFormat:@"%ld",_badgesVO.num_noVistosVideos];
        }else{
            cell.img_globito.hidden = YES;
            cell.lbl_not.hidden     = NO;
            cell.lbl_not.text       = @"";
        }
    } else if([gastosDeViaje.identyfier isEqualToString:@"6"]) {
        if(_badgesVO.num_noVistosComunicados != 0){
            cell.img_globito.hidden = NO;
            cell.lbl_not.hidden     = NO;
            cell.lbl_not.text       = [NSString stringWithFormat:@"%ld",_badgesVO.num_noVistosComunicados];
        }else{
            cell.img_globito.hidden = YES;
            cell.lbl_not.hidden     = NO;
            cell.lbl_not.text       = @"";
        }
    } else if([gastosDeViaje.identyfier isEqualToString:@"10"]) {
           if(_badgesVO.num_noVistosCampana != 0){
               cell.img_globito.hidden = NO;
               cell.lbl_not.hidden     = NO;
               cell.lbl_not.text       = [NSString stringWithFormat:@"%ld",_badgesVO.num_noVistosCampana];
           }else{
               cell.img_globito.hidden = YES;
               cell.lbl_not.hidden     = NO;
               cell.lbl_not.text       = @"";
           }
    } else if([gastosDeViaje.identyfier isEqualToString:@"1"]) {
        NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"SAVINGS_NUMBER"]];
        int firstValue = [savedValue intValue];
        if (firstValue > 0) {
          cell.img_globito.hidden = NO;
          cell.lbl_not.hidden = NO;
          cell.lbl_not.text = savedValue;
        } else {
          cell.img_globito.hidden = YES;
          cell.lbl_not.hidden = YES;
          cell.lbl_not.text = @"";
        }
    } else if([gastosDeViaje.identyfier isEqualToString:@"7"]) {
        NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TRAVEL_NUMBER"]];
        int firstValue = [savedValue intValue];
        if (firstValue > 0) {
          cell.img_globito.hidden = NO;
          cell.lbl_not.hidden = NO;
          cell.lbl_not.text = savedValue;
        } else {
          cell.img_globito.hidden = YES;
          cell.lbl_not.hidden = YES;
          cell.lbl_not.text = @"";
        }
    } else if([gastosDeViaje.identyfier isEqualToString:@"8"]) {
        NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAY_NUMBER"]];
        int firstValue = [savedValue intValue];
        if (firstValue > 0) {
           cell.img_globito.hidden = NO;
           cell.lbl_not.hidden = NO;
           cell.lbl_not.text = savedValue;
        } else {
           cell.img_globito.hidden = YES;
           cell.lbl_not.hidden = YES;
           cell.lbl_not.text = @"";
        }
    } else if([gastosDeViaje.identyfier isEqualToString:@"13"]){
        NSString *iconNmame = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TITLE_WHEATHER"]];
        if ([iconNmame isEqualToString:@""] || [iconNmame containsString:@"(null)"]) {
            iconNmame = @"Clima organizacional";
        }
        cell.lblTitle.text = iconNmame;
        cell.img_globito.hidden = YES;
        cell.lbl_not.hidden     = NO;
        cell.lbl_not.text = @"";
    }else{
      cell.img_globito.hidden = YES;
      cell.lbl_not.hidden     = NO;
      cell.lbl_not.text = @"";
    }
    return cell;
}

//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    UserServiceVM* seviceCaller = [[UserServiceVM alloc] init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
   // [timer sendVisits:seccion access:@"0"];
    seviceCaller = servicesArray[indexPath.row];
    [SimplePersistance setBeneficiosDesdeMenu:false];
    if ([seviceCaller.identyfier isEqualToString:@"1"]) {
        // Fondo de Ahorro
            LoansSavingFoundViewController *loansNavigation = [[LoansSavingFoundViewController alloc]initWithNibName:@"LoansSavingFoundViewController" bundle:[NSBundle mainBundle]];
            [self.navigationController pushViewController:loansNavigation animated:YES]; 
      
    } else if ([seviceCaller.identyfier isEqualToString:@"2"]){
        // Beneficios
            BenefitsMainViewController *contentView = [[BenefitsMainViewController alloc]initWithNibName:@"BenefitsMainViewController" bundle:[NSBundle mainBundle]];
            [self.navigationController pushViewController:contentView animated:YES];
    } else if([seviceCaller.identyfier isEqualToString:@"3"]){
        // Cartas Laborales
            EmploymentLettersMenuViewController *letter = [[EmploymentLettersMenuViewController alloc]initWithNibName:@"EmploymentLettersMenuViewController" bundle:[NSBundle mainBundle]];
            [self.navigationController pushViewController:letter animated:YES];
    } else if([seviceCaller.identyfier isEqualToString:@"4"]) { // comprobantes de nomina
            ComprobanteDeNominaMenuViewController *voucher = [[ComprobanteDeNominaMenuViewController alloc]initWithNibName:@"ComprobanteDeNominaMenuViewController" bundle:[NSBundle mainBundle]];
            [self.navigationController pushViewController:voucher animated:YES];
    } else if([seviceCaller.identyfier isEqualToString:@"5"]) {
        //vdeos visionarios
            UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
            UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"visionaryController"];
            VisionaryViewController *visionario = (VisionaryViewController *) vc;
            visionario.accessOption = @"1";
            [self.navigationController pushViewController:visionario animated:YES];
    } else if([seviceCaller.identyfier isEqualToString:@"6"]) {
        //comunicados
            UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
            UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"comunicationController"];
            NoticesViewController *comunicacion = (NoticesViewController *) vc;
            comunicacion.accessOption = @"1";
            [self.navigationController pushViewController:comunicacion animated:YES];
    } else if([seviceCaller.identyfier isEqualToString:@"7"]) {//Gastos de viaje
            int manager = [SimplePersistance GetUserInfo].EsGte;
            int substitute = [SimplePersistance GetUserInfo].EsSuplente;
            if ([self checkRecheability]) {
                if (manager == 1 || substitute == 1) {
                    GastosDeViajeViewController *gastos = [[GastosDeViajeViewController alloc]initWithNibName:@"GastosDeViajeViewController" bundle:[NSBundle mainBundle]];
                    [self.navigationController pushViewController:gastos animated:YES];
                } else {
                    RequestControlsViewController *solicitud = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
                    [self.navigationController pushViewController:solicitud animated:YES];
                }
            }
    } else if([seviceCaller.identyfier isEqualToString:@"8"]) {     //Solicitd de vacaciones
            if ([self checkRecheability]) {
                hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                [hud showInView:self.view animated:YES];
                NSString *numEmpleado = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                // Fail-closed: mientras no llegue la respuesta, "Dias adicionales" queda oculta.
                [ManagerHolidaysWS setAdditionalDaysEnabled:NO];
                [ManagerHolidaysWS getHolidayRoleForEmployee:numEmpleado successBlock:^(id data) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self->hud dismiss];
                        NSLog(@"[HolidayRole] Respuesta completa: %@", data);
                        int isManager = 0;
                        int isSubstituto = 0;
                        @try {
                            NSDictionary *response = data[@"data"][@"response"];
                            NSLog(@"[HolidayRole] response dict: %@", response);
                            isManager    = [ManagerHolidaysWS holidayResponse:response hasRole:@"LIDER"] ? 1 : 0;
                            isSubstituto = [ManagerHolidaysWS holidayResponse:response hasRole:@"SUPLENTE"] ? 1 : 0;
                            id personIdRaw          = response[@"personId"];
                            id assignmentIdRaw      = response[@"assignmentId"];
                            id legalEntityIdRaw     = response[@"legalEntityId"];
                            id managerNameRaw       = response[@"managerName"];
                            id managerIdRaw         = response[@"managerId"]; // personId del gerente del trabajador (para notif.)
                            id personIdGerenteRaw   = response[@"personIdGerente"];
                            id assignmentIdGerenteRaw = response[@"assignmentIdGerente"];
                            NSString *personId      = (personIdRaw      && personIdRaw      != [NSNull null]) ? [NSString stringWithFormat:@"%@", personIdRaw]      : @"";
                            NSString *assignmentId  = (assignmentIdRaw  && assignmentIdRaw  != [NSNull null]) ? [NSString stringWithFormat:@"%@", assignmentIdRaw]  : @"";
                            NSString *legalEntityId = (legalEntityIdRaw && legalEntityIdRaw != [NSNull null]) ? [NSString stringWithFormat:@"%@", legalEntityIdRaw] : @"";
                            NSString *managerName   = (managerNameRaw   && managerNameRaw   != [NSNull null]) ? [NSString stringWithFormat:@"%@", managerNameRaw]   : @"";
                            NSString *employeeManagerId = (managerIdRaw && managerIdRaw != [NSNull null]) ? [NSString stringWithFormat:@"%@", managerIdRaw] : @"";
                            NSString *personIdGerente     = (personIdGerenteRaw     && personIdGerenteRaw     != [NSNull null]) ? [NSString stringWithFormat:@"%@", personIdGerenteRaw]     : @"";
                            NSString *assignmentIdGerente = (assignmentIdGerenteRaw && assignmentIdGerenteRaw != [NSNull null]) ? [NSString stringWithFormat:@"%@", assignmentIdGerenteRaw] : @"";
                            if (personId.length > 0)      [[NSUserDefaults standardUserDefaults] setObject:personId      forKey:@"HOLIDAYS_PERSON_ID"];
                            if (assignmentId.length > 0)  [[NSUserDefaults standardUserDefaults] setObject:assignmentId  forKey:@"HOLIDAYS_ASSIGNMENT_ID"];
                            if (legalEntityId.length > 0) [[NSUserDefaults standardUserDefaults] setObject:legalEntityId forKey:@"HOLIDAYS_LEGAL_ENTITY_ID"];
                            if (managerName.length > 0)   [[NSUserDefaults standardUserDefaults] setObject:managerName   forKey:@"HOLIDAYS_MANAGER_NAME"];
                            // Guardar el managerId (personId del gerente del trabajador) para enviarlo en POST /vacations (notificaciones).
                            if (employeeManagerId.length > 0) [[NSUserDefaults standardUserDefaults] setObject:employeeManagerId forKey:@"HOLIDAYS_EMPLOYEE_MANAGER_ID"];
                            // Guarda ambos roles; por defecto entra como gerente y la suplencia se activa desde
                            // la opción "Acceder como suplente" (DashboardHolidayModuleViewController).
                            [ManagerHolidaysWS saveHolidayRoleWithManager:isManager substitute:isSubstituto personIdGerente:personIdGerente assignmentIdGerente:assignmentIdGerente];
                            // Bandera global "Dias adicionales" (funcionalidades.diasAdicionales): solo en memoria.
                            [ManagerHolidaysWS setAdditionalDaysEnabled:[ManagerHolidaysWS holidayResponseAdditionalDaysEnabled:response]];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            NSLog(@"[HolidayRole] saved personId=%@ assignmentId=%@ legalEntityId=%@ managerPersonId=%@ managerAssignmentId=%@", personId, assignmentId, legalEntityId, personIdGerente, assignmentIdGerente);
                        } @catch (NSException *e) {
                            NSLog(@"[HolidayRole] Excepcion parseando respuesta: %@", e);
                        }
                        NSLog(@"[HolidayRole] isManager=%d  isSubstituto=%d", isManager, isSubstituto);
                        // BUG anterior: [SimplePersistance GetUserInfo] devuelve una NUEVA instancia cada vez, así
                        // que asignar .EsGte/.EsSuplente sobre esa copia no guardaba nada. Escribimos directo al
                        // singleton Colaborador y también persistimos en NSUserDefaults para consultas rápidas.
                        [Colaborador sharedInstance].EsGte      = isManager;
                        [Colaborador sharedInstance].EsSuplente = isSubstituto;
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        [self navigateToHolidayDashboardWithManager:isManager substitute:isSubstituto];
                    });
                } errorBlock:^(id error) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self->hud dismiss];
                        NSLog(@"[HolidayRole] ERROR llamando al endpoint: %@", error);
                        [ManagerHolidaysWS setAdditionalDaysEnabled:NO];
                        int manager   = [SimplePersistance GetUserInfo].EsGte;
                        int substitute= [SimplePersistance GetUserInfo].EsSuplente;
                        [self navigateToHolidayDashboardWithManager:manager substitute:substitute];
                    });
                }];
            }
    } else if([seviceCaller.identyfier isEqualToString:@"9"]) { //universidad
        if ([self checkRecheability]) {
            [timer sendVisits:@"24" access:@"0"];
            [self callUrlToken:@"url_universidad"];
        }
    } else if([seviceCaller.identyfier isEqualToString:@"10"]) {//videos - quedate en casa
        UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
        UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"stayHomeController"];
        StayHomeViewController *videos = (StayHomeViewController *) vc;
        videos.accessOption = @"1";
        [self.navigationController pushViewController:videos animated:YES];
    }
    else if([seviceCaller.identyfier isEqualToString:@"11"]) {//COVID
        if ([self checkRecheability]) {
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COVID_SURVEY"]];
            if ([checkModule containsString:@"YES"]) {
                [hud dismiss];
                [self presentViewController:[Alerts alertForInactiveModule:15] animated:YES completion:nil];
            } else {
                [timer sendVisits:@"25" access:@"0"];
                [self callUrlToken:@"url_cuestionario_covid"];
            }
        }
    } else if([seviceCaller.identyfier isEqualToString:@"12"]){
        //Lectura de QR
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_QR"]];
        if([checkModule containsString:@"YES"]){
            [hud dismiss];
            [self presentViewController:[Alerts alertForInactiveModule:11] animated:YES completion:nil];
        } else {
            QRCodeReader *reader = [QRCodeReader readerWithMetadataObjectTypes:@[AVMetadataObjectTypeQRCode]];
            QRCodeReaderViewController *vc = [QRCodeReaderViewController readerWithCancelButtonTitle:@"Cancel" codeReader:reader startScanningAtLoad:YES showSwitchCameraButton:YES showTorchButton:YES];
            vc.modalPresentationStyle = UIModalPresentationFormSheet;
            vc.delegate = self;
            
            NSDictionary *jsonBodyDictUno = @{@"opcion" : [NSNumber numberWithInt:3], @"empleado" : [NSNumber numberWithInt:numeroEmpleado], @"id" : uuid, @"correo" : emailEmpleado};
                            
            [QRWSFacade qrReadingByEmployee:numeroEmpleado andParams:jsonBodyDictUno successBlock:^(id data){
                int estadoUno = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"iEstado"] intValue];
                NSString *sMensaje = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"sMensaje"];
                
                if(estadoUno == 1 || estadoUno == 0){
                    [self presentViewController:vc animated:YES completion:NULL];
                }else{
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:sMensaje titleButton:@"OK" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:13] animated:YES completion:nil];
                }
            } errorBlock:^(id error){
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Ocurrió un error inesperado" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:@"-13" whitFontSize:0] animated:YES completion:nil];
            }];
        }
    } else if([seviceCaller.identyfier isEqualToString:@"13"]) {
        //Clima organizacional
        if ([self checkRecheability]) {
            [self callUrl:@"url_cima_organizacional"];
        }
    }  else if([seviceCaller.identyfier isEqualToString:@"14"]) {
        //vancantes internas
        if ([self checkRecheability]) {
            [timer sendVisits:@"26" access:@"0"];
            [self callUrl:@"url_vacantes_internas"];
            
        }
    }else if ([seviceCaller.identyfier isEqualToString:@"15"]) {
        //linea de denuncia
        if ([self checkRecheability]) {
            [self callUrl:@"url_linea_de_denuncia"];
        }
    }else if ([seviceCaller.identyfier isEqualToString:@"16"]) {
        //Calculadora para el retiro
        WelcomeCalculatorViewController *contentView = [[WelcomeCalculatorViewController alloc]initWithNibName:@"WelcomeCalculatorViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:contentView animated:YES];
    } else if ([seviceCaller.identyfier isEqualToString:@"17"]) {
        //Oracle Celula
        if ([self checkRecheability]) {
            [timer sendVisits:@"27" access:@"0"];
            [self callUrl:@"url_celula"];
        }
    } else if ([seviceCaller.identyfier isEqualToString:@"18"]) {
        GafeteViewController *gafeteVC = [[GafeteViewController alloc] init];
        [gafeteVC configureForCompany];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendVisits:@"28" access:@"0"];
        [self presentViewController:gafeteVC animated:YES completion:nil];
    } /*else if ([seviceCaller.identyfier isEqualToString:@"19"]) {
        ConvencionesControlViewViewController *convencionVC = [[ConvencionesControlViewViewController alloc] init];
        convencionVC.convencionVo = self->_convencionVO;

        [self presentViewController:convencionVC animated:YES completion:nil];
    } */
    else if ([seviceCaller.identyfier isEqualToString:@"20"]) {
        NSURL *customAppURL = [NSURL URLWithString:@"bienestarcoppel://home"];
        NSURL *appStoreURL = [NSURL URLWithString:@"https://apps.apple.com/mx/app/bienestar-integral-coppel/id1588315991"];
        
        UIApplication *application = [UIApplication sharedApplication];
        
        if ([application canOpenURL:customAppURL]) {
            [application openURL:customAppURL options:@{} completionHandler:^(BOOL success) {
                if (!success) {
                    [application openURL:appStoreURL options:@{} completionHandler:nil];
                }
            }];
        } else {
            [application openURL:appStoreURL options:@{} completionHandler:nil];
        }
    }
}
-(void)callUrl:(NSString *)key
{
    NSDictionary *links = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"links_externos"];
    NSString *url = [links valueForKey:key];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url] options:@{} completionHandler:^(BOOL success) {}];
}
-(void)callUrlToken:(NSString *)key
{
    NSDictionary *links = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"links_externos"];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[links valueForKey:key]] options:@{} completionHandler:^(BOOL success) {}];
}
//Delegado del CollectionView, se activa al inicio del Drag de un item en el collectionview.
- (NSArray<UIDragItem *> *)collectionView:(UICollectionView *)collectionView itemsForBeginningDragSession:(id<UIDragSession>)session atIndexPath:(NSIndexPath *)indexPath {
    UserServiceVM* gastosDeViaje = [[UserServiceVM alloc] init];
    gastosDeViaje = servicesArray[indexPath.row];
    NSItemProvider *itemProvider = [[NSItemProvider alloc] initWithItem:gastosDeViaje.title typeIdentifier:@"itemNew"];
    UIDragItem *dragItem = [[UIDragItem alloc] initWithItemProvider:itemProvider];
    dragItem.localObject = servicesArray[indexPath.row];
    return @[dragItem];
}

//Delegado del CollectionView, se activa al momento de soltar el item en el collectionview.
- (UICollectionViewDropProposal *)collectionView:(UICollectionView *)collectionView dropSessionDidUpdate:(id<UIDropSession>)session withDestinationIndexPath:(nullable NSIndexPath *)destinationIndexPath {
    
    if (session.localDragSession != nil) {
        if (collectionView.hasActiveDrag == YES) {
            return [[UICollectionViewDropProposal alloc] initWithDropOperation:UIDropOperationMove intent:UICollectionViewDropIntentInsertAtDestinationIndexPath];
        } else {
            return [[UICollectionViewDropProposal alloc] initWithDropOperation:UIDropOperationCancel intent:UICollectionViewDropIntentInsertAtDestinationIndexPath];
        }
    } else {
        return [[UICollectionViewDropProposal alloc] initWithDropOperation:UIDropOperationForbidden intent:UICollectionViewDropIntentInsertAtDestinationIndexPath];
    }
    return nil;
}

//Delegado del CollectionView, se activa para hacer la animacion dependiendo del estado del drag and drop.
- (void)collectionView:(UICollectionView *)collectionView performDropWithCoordinator:(id<UICollectionViewDropCoordinator>)coordinator {
    NSIndexPath *newIndexPath = [[NSIndexPath alloc] init];
    NSIndexPath *destinationIndexPath = coordinator.destinationIndexPath;
    if (destinationIndexPath != nil) {
        newIndexPath = destinationIndexPath;
    } else {
        long newSection = collectionView.numberOfSections-1;
        long row = [collectionView numberOfItemsInSection:newSection];
        newIndexPath = [NSIndexPath indexPathForRow:row inSection:newSection];
    }
    
    switch (coordinator.proposal.operation) {
        case UIDropOperationMove:
            //NSLog(@"SE MUEVE");
            [self reorderItems:coordinator destinationIndexPath:destinationIndexPath collectionView:collectionView];
            break;
        case UIDropOperationCancel:
            //NSLog(@"SE CANCELA");
            break;
        default:
            break;
    }
}

//Metodo para reordenar los items del CollectionView, necesita tres parametros que son: UICollectionViewDropCoordinator, el indexpath nuevo y el collectionview.
-(void)reorderItems:(id<UICollectionViewDropCoordinator>)coorinator destinationIndexPath:(NSIndexPath*)indexPath collectionView:(UICollectionView *)collectionView {
    NSArray<id<UICollectionViewDropItem>>*items = coorinator.items;
    if (items.count == 1) {
        id<UICollectionViewDropItem>firstItem = items.firstObject;
        NSIndexPath *newIndexPath = firstItem.sourceIndexPath;
        NSIndexPath *dIndexPath = indexPath;
        if (dIndexPath == nil) {
            //NSLog(@"d index = %@", dIndexPath);
            //NSLog(@"indexpath %@", indexPath);
            return;
        }else{
            if (dIndexPath.row >= [collectionView numberOfItemsInSection:0]) {
                dIndexPath = [NSIndexPath indexPathForRow:[collectionView numberOfItemsInSection:0]-1 inSection:0];
            }
            [collectionView performBatchUpdates:^{
                [servicesArray removeObjectAtIndex:newIndexPath.row];
                [servicesArray insertObject:firstItem.dragItem.localObject atIndex:dIndexPath.row];
                [collectionView deleteItemsAtIndexPaths:@[newIndexPath]];
                [collectionView insertItemsAtIndexPaths:@[dIndexPath]];
                [coorinator dropItem:firstItem.dragItem toItemAtIndexPath:dIndexPath];
            } completion:^(BOOL finished) {
                //NSLog(@"REORDERED");
                //NSLog(@"%@", servicesArray);
                UserVO *user = [SimplePersistance GetUserInfo];
                RealmFacade *rlm = [RealmFacade sharedInstance];
                NSString *userMail = user.email;
                [rlm updateDashboardUserOrder:self->servicesArray forUser:userMail];
                [collectionView reloadData];
            }];
        }
    }
}

- (void)navigateToHolidayDashboardWithManager:(int)manager substitute:(int)substitute {
    if (manager == 1 || substitute == 1) {
        DashboardHolidayModuleViewController *holidayOptions = [[DashboardHolidayModuleViewController alloc] initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:holidayOptions animated:YES];
    } else {
        WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc] initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:holidayModule animated:YES];
    }
}

#pragma mark Holidays Request Service.
//LLAMADO AL SERVICIO DE VACACIONES

-(void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableDictionary*)dates {
    [WorkerHolidayWS workerHoliday:employeNumber option:optionNumber folio:folioID managerNumber:managerNumber substituteNumber:substituteNumber replacementNumber:replacementNumber dates:dates successBlock:^(id data) {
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
        } else {
            [self->hud dismiss];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            int gerente = [[result valueForKey:@"gerente"] intValue];
            int suplente = [[result valueForKey:@"suplente"] intValue];
            if ((gerente == 1 || suplente == 1)) {
                DashboardHolidayModuleViewController *holidayOptions = [[DashboardHolidayModuleViewController alloc]initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
                [self.navigationController pushViewController:holidayOptions animated:YES];
            } else {
                WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc]initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
                [self.navigationController pushViewController:holidayModule animated:YES];
            }
        }
    } errorBlock:^(id error) {
        [self->hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}



#pragma mark Llammado al servicio (Cargar la pantalla principal).
//LLAMADO AL SERVICIO DE HOME - cargar la pantalla principal
-(void)requestsVisionariesService:(int)number option:(int)clv_option {
  [DashboardWSFacade visionariesRequestsByEmployee:number option:clv_option successBlock:^(id data) {
    BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([responseData.status isEqualToString:@"ERROR"]) {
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
        NSMutableArray *resultBadges = [[[data objectForKey:@"data"] objectForKey:@"response"]objectForKey:@"Badges"];
        self->_badgesVO  = [Parser tryParseData:resultBadges toObjectOfClass:[BadgesVO class]];
        NSMutableArray *convencion = [[[data objectForKey:@"data"] objectForKey:@"response"]objectForKey:@"convencion"];
        self->_convencionVO  = [Parser tryParseData:convencion[0] toObjectOfClass:[ConvencionVO class]];
      /*
        if (self->_convencionVO.convencion_id == 1){
            UserServiceVO* comprobanteNomina = [[UserServiceVO alloc] init];
            comprobanteNomina.title = @"Convenciones";
            comprobanteNomina.image = @"iconIdentity";
            comprobanteNomina.identyfier = @"19";
            [self->servicesArray addObject:[[UserServiceVM alloc] initWithModel:comprobanteNomina]];
        }*/
        if (self->_badgesVO.opc_encuesta == 1) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"CHECK_POLL"];
        [[NSUserDefaults standardUserDefaults] synchronize];
            [self->_pullNotifyImage setHidden:NO];
      }else{
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"CHECK_POLL"];
        [[NSUserDefaults standardUserDefaults] synchronize];
          [self->_pullNotifyImage setHidden:YES];
      }

      NSMutableArray *resultCarrusel = [[[data objectForKey:@"data"] objectForKey:@"response"]objectForKey:@"Carrusel"];
      for (int i = 0; i<resultCarrusel.count; i++) {
        CarouselVO *carouselVO = [[CarouselVO alloc]init];
        carouselVO  = [Parser tryParseData:resultCarrusel[i] toObjectOfClass:[CarouselVO class]];
          [self->_carouselItems addObject:carouselVO];
      }
        NSNumber *chatActive = [NSNumber numberWithInteger: [[[[data objectForKey:@"data"] objectForKey:@"response"]valueForKey:@"clv_chatActivo"] intValue]];
        [[NSUserDefaults standardUserDefaults] setObject:chatActive forKey:@"chatHome"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        if ([chatActive intValue] != 1) {
        //if (false) {
            [self->_chatButton setHidden:YES];
        } else {
            [self->_chatButton setHidden:NO];
        }
        [self->servicesCollection reloadData];
        [self->hud dismiss];
    }
  } errorBlock:^(id error) {
      [self->hud dismiss];
     [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
  }];
}
//SE REVISA CONEXIÓN A INTERNET
-(BOOL)checkRecheability {
    if(![[ReachabilityManager sharedInstance] isReachable]){
        if (_pushPolls == TRUE) {
            return YES;
        } else {
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:@"-13" whitFontSize:0] animated:YES completion:nil];
              return NO;
        }
    } else {
        return YES;
    }
}

@end

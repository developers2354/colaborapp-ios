//
//  DashboardHolidayModuleViewController.m
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "DashboardHolidayModuleViewController.h"
#import "WorkerHolidayDashboardViewController.h"
#import "DashboardOptionsHolidayModuleViewController.h"
#import "HolidayOptionsCollectionViewCell.h"
#import "WorkerHolidayDatesVO.h"
#import "ManagerHolidaysWS.h"

// Opción "Acceder como suplente" para el gerente que además es suplente de otro gerente (no viene de secciones).
static const int kHolidaySubstituteOptionId = 17;

@interface DashboardHolidayModuleViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    AppDelegate *appDel;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    NSMutableArray *loadSubArrray;
    DeskChatViewController *action;
    NSString *seccion;
    NSString *accessWorker;
}
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *pollButton;
@property (weak, nonatomic) IBOutlet UIImageView *redDotImage;
@property (weak, nonatomic) IBOutlet UILabel *tiitleLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

//PRIMERA PANTALLA DE DASHBOARD DE GERENTE. /OPCIONES

@implementation DashboardHolidayModuleViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    action = [[DeskChatViewController alloc]init];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    appDel.holidaysOn = NO;
    //VALIDACIÓN PARA EL PUNTO ROJO EN LA ENCUESTA
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redDotImage setHidden:NO];
    }
    NSString *zero = @"0";
    [[NSUserDefaults standardUserDefaults] setObject:zero forKey:@"HOLIDAY_NUMBER"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    revealController = [self revealViewController];
    if (revealController)
    {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        // Origin Validation
        UserVO *user = [SimplePersistance GetUserInfo];
        if(user.beneficiosDesdeMenu){
            [_backButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    loadSubArrray = [[NSMutableArray alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    [self loadSubSections];
    _optionsCollection.delegate = self;
    _optionsCollection.dataSource = self;
    [_optionsCollection registerNib:[UINib nibWithNibName:@"HolidayOptionsCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"HolidayOptionsCell"];
    
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion = @"10";
    accessWorker = @"1";
    [[NSUserDefaults standardUserDefaults] synchronize];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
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
}

//ACCIONES PARA BOTONES

- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:accessWorker];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)pollAction:(id)sender {
    if (![getStuff checkSectionValidation:@"Encuestas"]) {
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_ENCUESTAS"]];
        if ([checkModule containsString:@"YES"]) {
          [self presentViewController:[Alerts alertForInactiveModule:9] animated:YES completion:nil];
        } else {
            if ([pollCheck checkPolls]) {
                UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
                PollsViewController *vc = (PollsViewController *)[main instantiateViewControllerWithIdentifier:@"pollTypeOneController"];
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                vc.modalPresentationStyle = UIModalPresentationCustom;
                vc.delegate = self;
                [self presentViewController:vc animated:YES completion:nil];
            } else {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"No hay encuestas nuevas" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            };
        }
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Vacaciones gerente"];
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

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

//DELEGADO DE ENCUESTAS PARA QUITAR EL ICONO ROJO DE LA ENCUESTA
- (void)changePollUI {
    [_redDotImage setHidden:YES];
}

#pragma mark - Load subsections
-(void)loadSubSections {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            WorkerHolidayDatesVO *holidaySelect = [[WorkerHolidayDatesVO alloc] init];
            if (sectionJson.idu_seccion == 15) {
                holidaySelect.idu_seccion = sectionJson.idu_seccion;
                holidaySelect.subseccion_nombre = @"Acceder como colaborador";
                holidaySelect.nombreImagen = [self getImageIcon:15];
                [loadSubArrray addObject:holidaySelect];
            } else if (sectionJson.idu_seccion == 16) {
                [loadSubArrray addObjectsFromArray:[[[self managerOptions] reverseObjectEnumerator] allObjects]];
            }
        }
        loadSubArrray = [[[loadSubArrray reverseObjectEnumerator] allObjects] mutableCopy];
    } else {
        [loadSubArrray addObjectsFromArray:[self managerOptions]];
        WorkerHolidayDatesVO *holidaySelect = [[WorkerHolidayDatesVO alloc] init];
        holidaySelect.idu_seccion = 15;
        holidaySelect.subseccion_nombre = @"Acceder como colaborador";
        holidaySelect.nombreImagen = [self getImageIcon:15];
        [loadSubArrray addObject:holidaySelect];
    }
    [_optionsCollection reloadData];
}

// Opciones de administración (igual que Android): si solo es suplente, la opción dice "suplente" en lugar de
// "gerente"; si es gerente y además suplente, se agrega "Acceder como suplente" junto a "Acceder como gerente".
-(NSArray<WorkerHolidayDatesVO *> *)managerOptions {
    NSMutableArray *options = [NSMutableArray array];
    WorkerHolidayDatesVO *managerOption = [[WorkerHolidayDatesVO alloc] init];
    managerOption.idu_seccion = 16;
    managerOption.subseccion_nombre = [ManagerHolidaysWS holidayIsSubstituteOnly] ? @"Acceder como suplente" : @"Acceder como gerente";
    managerOption.nombreImagen = [self getImageIcon:16];
    [options addObject:managerOption];
    if ([ManagerHolidaysWS holidayHasDualRole]) {
        WorkerHolidayDatesVO *substituteOption = [[WorkerHolidayDatesVO alloc] init];
        substituteOption.idu_seccion = kHolidaySubstituteOptionId;
        substituteOption.subseccion_nombre = @"Acceder como suplente";
        substituteOption.nombreImagen = [self getImageIcon:16];
        [options addObject:substituteOption];
    }
    return options;
}

-(NSString*)getImageIcon:(int)IDHoliday {
    NSString *imageName = @"";
    switch (IDHoliday){
        case 15: imageName = @"icono_colaborador";
        break;
        case 16: imageName = @"icono_gerente";
        break;
        break;
    }
    return imageName;
}


#pragma mark - UICollectionView Delegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"HolidayOptionsCell";
    HolidayOptionsCollectionViewCell * cell = [_optionsCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    WorkerHolidayDatesVO *managerVO = loadSubArrray[indexPath.row];
    cell.iconOptionImage.image = [UIImage imageNamed:managerVO.nombreImagen];
    cell.accessTextLabel.text = managerVO.subseccion_nombre;
    cell.tag = managerVO.idu_seccion;
    cell.contentOptionView.layer.cornerRadius = 5;
    cell.contentView.layer.cornerRadius = 6;
    cell.contentView.layer.masksToBounds = YES;
   // cell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    cell.layer.shadowOffset = CGSizeMake(1, 2);
    cell.layer.shadowOpacity = 1;
    cell.layer.shadowRadius = 6;
    cell.clipsToBounds = NO;
    cell.layer.masksToBounds = NO;
    return cell;
}

//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    WorkerHolidayDatesVO *managerVO = loadSubArrray[indexPath.row];
    if (managerVO.idu_seccion == 15) {
        WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc]initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:holidayModule animated:YES];
    } else {
        // Gerente usa su propio equipo; Suplencia usa el contexto del gerente suplido.
        if (managerVO.idu_seccion == kHolidaySubstituteOptionId) {
            [ManagerHolidaysWS activateHolidaySubstituteRole];
        } else {
            [ManagerHolidaysWS activateHolidayManagerRole];
        }
        DashboardOptionsHolidayModuleViewController *holidaysOption = [[DashboardOptionsHolidayModuleViewController alloc]initWithNibName:@"DashboardOptionsHolidayModuleViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:holidaysOption animated:YES];
    }
}

@end

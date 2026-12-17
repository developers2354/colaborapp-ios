//
//  DashboardOptionsHolidayModuleViewController.m
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "DashboardOptionsHolidayModuleViewController.h"
#import "ManagerListViewController.h"
#import "AdditionalDaysListViewController.h"
#import "WorkerHolidaysCalendarViewController.h"
#import "HolidaySubstitutionViewController.h"
#import "HolidayManagerOptionsCollectionViewCell.h"
#import "WorkerHolidayDatesVO.h"
#import "ManagerHolidaysWS.h"

@interface DashboardOptionsHolidayModuleViewController () <PushNavigationDelegate> {
    NSMutableArray *loadSubSectionArrray;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;

@end

@implementation DashboardOptionsHolidayModuleViewController

//OPCIONES DE GERENTE

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    getStuff = [[GetSectionIDandImage alloc] init];
    loadSubSectionArrray = [[NSMutableArray alloc] init];
    _holidayOptionCollection.delegate = self;
    _holidayOptionCollection.dataSource = self;
    [_holidayOptionCollection registerNib:[UINib nibWithNibName:@"HolidayManagerOptionsCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"HolidayManagerOptionsCell"];
    [self loadSubSections];
    // En modo suplencia (solo suplente o rol dual) se indica en el título con qué contexto se está trabajando.
    if ([ManagerHolidaysWS holidaySubstituteRoleActive]) {
        _titleLabel.text = @"Administrar vacaciones (suplencia)";
        _titleLabel.adjustsFontSizeToFitWidth = YES;
        _titleLabel.minimumScaleFactor = 0.6;
        if (_chatButton && _chatButton.superview == _titleLabel.superview) {
            [_titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_chatButton.leadingAnchor constant:-8].active = YES;
        }
    }
    
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer sendVisits:@"10" access:@"2"];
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

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones gerente opciones"];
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

#pragma mark - Load subsections
-(void)loadSubSections {
    // En modo suplencia (solo suplente, o gerente que entró como suplente) se muestran "Solicitud de
    // vacaciones" (13) y "Calendario" (14) con el equipo del gerente suplido; días adicionales (15) y
    // suplencias (16) son exclusivas del gerente en su propio contexto (igual que Android).
    BOOL substituteMode = [ManagerHolidaysWS holidaySubstituteRoleActive];
    // Igual que la web: si la bandera global "Dias adicionales" esta apagada no se muestra la opcion (15).
    BOOL additionalDaysEnabled = [ManagerHolidaysWS isAdditionalDaysEnabled];

    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            if (sectionJson.idu_seccion == 16 && sectionJson.subseccion.count > 0) {
                [subSectionsArray addObject:sectionJson.subseccion];
            }
        }
        if (subSectionsArray.count > 0) {
            NSArray *checkArray = subSectionsArray[0];
            for(int i = 0; i <checkArray.count; i++) {
                SubSectionVO *subItem = subSectionsArray[0][i];
                if (substituteMode && (subItem.idu_subseccion == 15 || subItem.idu_subseccion == 16)) continue;
                if (!additionalDaysEnabled && subItem.idu_subseccion == 15) continue;
                WorkerHolidayDatesVO *holidaySelect = [[WorkerHolidayDatesVO alloc] init];
                holidaySelect.idu_seccion = subItem.idu_subseccion;
                holidaySelect.subseccion_nombre = subItem.subseccion_nombre;
                holidaySelect.nombreImagen = [self getImageIcon:subItem.idu_subseccion];
                [loadSubSectionArrray addObject:holidaySelect];
            }
        }
    } else {
        for(int i = 0; i<4; i++) {
            // i==2 → idu_seccion=15 (Días adicionales), i==3 → idu_seccion=16 (Gestión suplencias).
            if (substituteMode && (i == 2 || i == 3)) continue;
            if (!additionalDaysEnabled && i == 2) continue;
            WorkerHolidayDatesVO *holidaySelect = [[WorkerHolidayDatesVO alloc] init];
            if (i == 0) {
                holidaySelect.idu_seccion = 13;
                holidaySelect.subseccion_nombre = @"Solicitud\nde vacaciones";
                holidaySelect.nombreImagen = [self getImageIcon:13];
            } else if (i == 1) {
                holidaySelect.idu_seccion = 14;
                holidaySelect.subseccion_nombre = @"Calendario de vacaciones";
                holidaySelect.nombreImagen = [self getImageIcon:14];
            } else if (i == 2) {
                holidaySelect.idu_seccion = 15;
                holidaySelect.subseccion_nombre = @"Días adicionales\n ";
                holidaySelect.nombreImagen = [self getImageIcon:15];
            } else {
                holidaySelect.idu_seccion = 16;
                holidaySelect.subseccion_nombre = @"Gestión de\nsuplencias";
                holidaySelect.nombreImagen = [self getImageIcon:16];
            }
            [loadSubSectionArrray addObject:holidaySelect];
        }
    }
    [_holidayOptionCollection reloadData];
}

-(NSString*)getImageIcon:(int)ID {
    NSString *imageName = @"";
    switch (ID){
        case 13: imageName = @"icono_vacaciones_gerente_solicitudes";
        break;
        case 14: imageName = @"icono_vacaciones_gerente_calendario";
        break;
        // 15 = Días adicionales (el imageset tiene versión clara y oscura).
        case 15: imageName = @"icono_vacaciones_gerente_dias_adicionales";
        break;
        // 16 = Gestión de suplencias: aún no hay ícono propio (Android tampoco muestra uno).
        case 16: imageName = @"";
        break;
    }
    return imageName;
}

#pragma mark - UICollectionView Delegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubSectionArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"HolidayManagerOptionsCell";
    HolidayManagerOptionsCollectionViewCell * cell = [_holidayOptionCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    WorkerHolidayDatesVO *holidaySelect = loadSubSectionArrray[indexPath.row];
    cell.optionImage.image = holidaySelect.nombreImagen.length > 0 ? [UIImage imageNamed:holidaySelect.nombreImagen] : nil;
    cell.optionTextLabel.text = holidaySelect.subseccion_nombre;
    cell.tag = holidaySelect.idu_seccion;
    cell.optionHolidayView.layer.cornerRadius = 5;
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
    WorkerRequestVO *managerVO = loadSubSectionArrray[indexPath.row];
    if (managerVO.idu_seccion == 13) {
        ManagerListViewController *managerList = [[ManagerListViewController alloc]initWithNibName:@"ManagerListViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:managerList animated:YES];
    } else if (managerVO.idu_seccion == 14) {
        WorkerHolidaysCalendarViewController *managerListCalendar = [[WorkerHolidaysCalendarViewController alloc]initWithNibName:@"WorkerHolidaysCalendarViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:managerListCalendar animated:YES];
    } else if (managerVO.idu_seccion == 15 && [ManagerHolidaysWS isAdditionalDaysEnabled]) {
        AdditionalDaysListViewController *managerListAdditionalDays = [[AdditionalDaysListViewController alloc]initWithNibName:@"AdditionalDaysListViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:managerListAdditionalDays animated:YES];
    } else if (managerVO.idu_seccion == 16) {
        HolidaySubstitutionViewController *substitution = [[HolidaySubstitutionViewController alloc] init];
        [self.navigationController pushViewController:substitution animated:YES];
    }
}

-(BOOL)checkFirebaseValdiation:(int)IDFirebase {
    int firebaseValue = 0;
    switch (IDFirebase){
        case 13: firebaseValue = 17;
        break;
        case 14: firebaseValue = 18;
        break;
        case 15: firebaseValue = 19;
        break;
        case 16: firebaseValue = 20;
        break;
    }
    if ([ModuleCheck checkModuleActive:firebaseValue]) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:firebaseValue] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return NO;
    } else {
        return YES;
    }
}

@end

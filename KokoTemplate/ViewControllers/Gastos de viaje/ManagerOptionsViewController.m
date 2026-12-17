//
//  ManagerOptionsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 5/20/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerOptionsViewController.h"
#import "GastosDeViajeViewController.h"
#import "WorkerRequestVO.h"
#import "ManagerOptionCollectionViewCell.h"

@interface ManagerOptionsViewController () <PushNavigationDelegate> {
    NSMutableArray *loadSubSectionArrray;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation ManagerOptionsViewController

//OPCIONES DE GERENTE

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer sendVisits:@"11" access:@"2"];
    getStuff = [[GetSectionIDandImage alloc] init];
    loadSubSectionArrray = [[NSMutableArray alloc] init];
    _managerOptionsCollection.delegate = self;
    _managerOptionsCollection.dataSource = self;
    [_managerOptionsCollection registerNib:[UINib nibWithNibName:@"ManagerOptionCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"ManagerCell"];
    [self loadSubSections];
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

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    if (_fromPush != YES) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        [SimplePersistance setBeneficiosDesdeMenu:true];
        GastosDeViajeViewController *solicitud = [[GastosDeViajeViewController alloc]initWithNibName:@"GastosDeViajeViewController" bundle:[NSBundle mainBundle]];
        solicitud.fromPush = YES;
        [self.navigationController.view.layer addAnimation:[Animations CATransitionMoveIn] forKey:nil];
        [self.navigationController pushViewController:solicitud animated:YES];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Gastos de viaje gerente opciones"];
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

-(void)setStyles {
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}


#pragma mark - Load subsections
-(void)loadSubSections {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            if (sectionJson.idu_seccion == 13 && sectionJson.subseccion.count > 0) {
                [subSectionsArray addObject:sectionJson.subseccion];
            }
        }
        if (subSectionsArray.count > 0) {
            NSArray *checkArray = subSectionsArray[0];
            for(int i = 0; i <checkArray.count; i++) {
                SubSectionVO *subItem = subSectionsArray[0][i];
                WorkerRequestVO *requestSelect = [[WorkerRequestVO alloc] init];
                requestSelect.idu_seccion = subItem.idu_subseccion;
                requestSelect.subseccion_nombre = subItem.subseccion_nombre;
                requestSelect.nombreImagen = [self getImageIcon:subItem.idu_subseccion];
                [loadSubSectionArrray addObject:requestSelect];
            }
        }
    } else {
        for(int i = 0; i<2; i++) {
            WorkerRequestVO *requestSelect = [[WorkerRequestVO alloc] init];
            if (i == 0) {
                requestSelect.idu_seccion = 11;
                requestSelect.subseccion_nombre = @"Autorizar solicitudes";
                requestSelect.nombreImagen = [self getImageIcon:11];
            } else {
                requestSelect.idu_seccion = 12;
                requestSelect.subseccion_nombre = @"Controles activos\ny liquidaciones";
                requestSelect.nombreImagen = [self getImageIcon:12];
            }
            [loadSubSectionArrray addObject:requestSelect];
        }
    }
    [_managerOptionsCollection reloadData];
}

-(NSString*)getImageIcon:(int)ID {
    NSString *imageName = @"";
    switch (ID){
        case 11: imageName = @"icnAuthorize";
        break;
        case 12: imageName = @"icnActiveControls";
        break;
    }
    return imageName;
}

#pragma mark - UICollectionView Delegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubSectionArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"ManagerCell";
    ManagerOptionCollectionViewCell * cell = [_managerOptionsCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    WorkerRequestVO *managerVO = loadSubSectionArrray[indexPath.row];
    cell.travelOptionImage.image = [UIImage imageNamed:managerVO.nombreImagen];
    cell.travelOptionLabel.text = managerVO.subseccion_nombre;
    cell.tag = managerVO.idu_seccion;
    return cell;
}

//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    WorkerRequestVO *managerVO = loadSubSectionArrray[indexPath.row];
    if (managerVO.idu_seccion == 11) {
        RequestControlsViewController *solicitud = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
        solicitud.fromRequestAuthorization = YES;
        solicitud.fromManagerAuto = YES;
        solicitud.fromManagerOptions = YES;
        [self.navigationController pushViewController:solicitud animated:YES];
    } else {
        RequestControlsViewController *solicitud = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
        solicitud.fromRequestAuthorization = YES;
        solicitud.fromManagerAuto = NO;
        solicitud.fromManagerOptions = YES;
        [self.navigationController pushViewController:solicitud animated:YES];
    }
}

-(BOOL)checkFirebaseValdiation:(int)IDFirebase {
    int firebaseValue = 0;
    switch (IDFirebase){
        case 11: firebaseValue = 15;
        break;
        case 12: firebaseValue = 16;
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

//
//  LoansSavingFoundViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/2/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LoansSavingFoundViewController.h"
#import "LoansSavingFoundFacade.h"
#import "SavingFund.h"
#import "Reachability.h"
#import "WithdrawViewController.h"
#import "PayViewController.h"
#import "AddiotonalSavingsViewController.h"
#import "LoansSavingFondCollectionViewCell.h"
#import "MyMovementsListViewController.h"

@interface LoansSavingFoundViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    AppDelegate *appDel;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    NSMutableArray *loadSubSectionsArrray;
    DeskChatViewController *action;
    NSString *seccion;
}

@property (weak, nonatomic) IBOutlet UILabel *cmlbl;
@property (weak, nonatomic) IBOutlet UILabel *sellMarginLabel;
@property (weak, nonatomic) IBOutlet UILabel *companyFundLabel;

@property (weak, nonatomic) IBOutlet UILabel *cmmlbl;
@property (weak, nonatomic) IBOutlet UILabel *sellMarginMoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *companyFundMoneyLabel;

@property (weak, nonatomic) IBOutlet UILabel *cclbl;
@property (weak, nonatomic) IBOutlet UILabel *additionalSavingsLabel;
@property (weak, nonatomic) IBOutlet UILabel *workersFundLabel;

@property (weak, nonatomic) IBOutlet UILabel *currentAcconutMoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalSavingsMoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *workersFundMoneyLabel;


@property (weak, nonatomic) IBOutlet UILabel *aerENameLabel;
@property (weak, nonatomic) IBOutlet UILabel *aerTNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *aerEMoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *aerTMoneyLabel;;


@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;

@property (weak, nonatomic) IBOutlet UIButton *backToHomeButton;
@property (weak, nonatomic) IBOutlet UIView *dataView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dataViewHeightConstraint;
@property (weak, nonatomic) IBOutlet UILabel *fondHeaderTitleLabel;

@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic, assign, readonly) CGFloat dataViewWithTwoRowsHeight; // altura sin AER
@property (nonatomic, assign, readonly) CGFloat dataViewWithThreeRowsHeight; // altura con AER

@end

@implementation LoansSavingFoundViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    action = [[DeskChatViewController alloc]init];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    getStuff = [[GetSectionIDandImage alloc] init];
    appDel.loanSavingsOn = NO;
    NSString *zero = @"0";
    [[NSUserDefaults standardUserDefaults] setObject:zero forKey:@"SAVINGS_NUMBER"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redPointImage setHidden:NO];
    }
    // altura sin AER por defecto al cargar la vista
    _dataViewWithThreeRowsHeight = _dataViewHeightConstraint.constant;
    _dataViewHeightConstraint.constant = self.dataViewWithTwoRowsHeight;
    //Menu
    revealController = [self revealViewController];
    if (revealController) {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        // Origin Validation
        UserVO *user = [SimplePersistance GetUserInfo];
        if(user.beneficiosDesdeMenu){
            [_backToHomeButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    loadSubSectionsArrray = [[NSMutableArray alloc] init];
    _fondCollectionView.delegate = self;
    _fondCollectionView.dataSource = self;
    [self loadSubSections];
    [_fondCollectionView registerNib:[UINib nibWithNibName:@"LoansSavingFondCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"FondCell"];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion = @"9";
    [timer sendVisits:seccion access:@"0"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                    selector:@selector(didEnterBackground:)
                            name:UIApplicationDidEnterBackgroundNotification
                            object:nil];

        [[NSNotificationCenter defaultCenter] addObserver:self
    selector:@selector(didBecomeActive:)
    name:UIApplicationDidBecomeActiveNotification
    object:nil];
}
// mps movido por seguridad

-(void)didEnterBackground:(NSNotification *)notification
{
    [self withdrawCreditAmountTextfield:YES];
}

-(void)didBecomeActive:(NSNotification *)notification
{
    [self withdrawCreditAmountTextfield:NO];
}

-(void)withdrawCreditAmountTextfield:(BOOL)hidden
{
 

}


-(void)viewWillAppear:(BOOL)animated {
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
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _dataView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.2f].CGColor;
    _dataView.layer.shadowOffset = CGSizeMake(3, 4);
    _dataView.layer.shadowOpacity = 1;
    _dataView.layer.shadowRadius = 10;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (CGFloat)dataViewWithTwoRowsHeight {
    // calculo de altura para dos filas
    return _dataViewWithThreeRowsHeight * (2.0 / 3.0);
}

- (IBAction)messageCenterNavigation:(id)sender {
    if (![getStuff checkSectionValidation:@"Encuestas"])  {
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
    } else {
    }
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    if(_fromCalculator == YES) {
        SWRevealViewController *revealController = [self revealViewController];
        UINavigationController *navigationViewController = nil;
        DashboardViewController *contentView = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController.view.layer addAnimation:[Animations CATransitionMoveIn] forKey:nil];
        navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
        [navigationViewController setNavigationBarHidden:YES];
        contentView.checkFromMenu = YES;
        [revealController pushFrontViewController:navigationViewController animated:YES];
    } else {
        UserVO *user = [SimplePersistance GetUserInfo];
        if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
            NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (IBAction)reloadAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}
- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro"];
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

//LLAMADO AL SERVICIO
-(void)setData {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    __weak typeof(self) weakSelf = self;
    [LoansSavingFoundFacade savingFundWithEmployeeNumber:idUser successBlock:^(id data) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
         if (!strongSelf) return;
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer stopTimer];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                } else {
                    UserVO *user = [SimplePersistance GetUserInfo];
                    if(user.beneficiosDesdeMenu) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation backNavigationForMenu:self.navigationController];
                    } else {
                        [self.navigationController popViewControllerAnimated:YES];
                    }
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            //CONVERSION Y FORMATO.
            SavingFund *savings = [[SavingFund alloc] init];
            savings = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[SavingFund class]];
            float margen = [savings.margenCredito floatValue]/100;
            _cmmlbl.text = [NSString stringWithFormat:@"$%@", [self formatValue:margen]];
            float margenCompra = [savings.margenCompra floatValue]/100;
            _sellMarginMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:margenCompra]];
            float fondoEmpresa = [savings.fondoEmpresa floatValue]/100;
            _companyFundMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:fondoEmpresa]];
            float cuentaCorriente = [savings.cuentaCorriente floatValue]/100;
            _currentAcconutMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:cuentaCorriente]];
            float ahorroAdicional = [savings.ahorroAdicional floatValue]/100;
            _additionalSavingsMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:ahorroAdicional]];
            float fondoTrabajador = [savings.fondoTrabajador floatValue]/100;
            _workersFundMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:fondoTrabajador]];
            strongSelf.aerENameLabel.text = savings.aerEName;
            float aerEValue = [savings.aerEValue floatValue]/100;
            strongSelf.aerEMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:aerEValue]];
            strongSelf.aerTNameLabel.text = savings.aerTName;
            float aerTValue = [savings.aerTValue floatValue]/100;
            strongSelf.aerTMoneyLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:aerTValue]];
            // si los campos AER no exiten, se reduce la altura de dataView.
            if (savings.aerEValue != nil || savings.aerTValue != nil) {
                strongSelf.dataViewHeightConstraint.constant = strongSelf.dataViewWithThreeRowsHeight;
            } else {
                strongSelf.dataViewHeightConstraint.constant = strongSelf.dataViewWithTwoRowsHeight;
            }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self hideErrorView];
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        //NSLog(@"%@", error);
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer stopTimer];
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

- (NSString*)formatValue:(float)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    [formatter setMinimumFractionDigits:2];
    NSString *totalValue = [NSString stringWithFormat:@"%.02f", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

#pragma mark - Reachability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [_dataView setHidden:YES];
        [self setData];
    } else {
        [self showErrorView];
    }
}

#pragma mark - Load subsections
-(void)loadSubSections {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            if (sectionJson.idu_seccion == 9 && sectionJson.subseccion.count > 0) {
                [subSectionsArray addObject:sectionJson.subseccion];
            }
        }
        if (subSectionsArray.count > 0) {
            NSArray *checkArray = subSectionsArray[0];
            for(int i = 0; i <checkArray.count; i++) {
                SubSectionVO *subItem = subSectionsArray[0][i];
                SavingFund *savingData = [[SavingFund alloc] init];
                savingData.idu_seccion = subItem.idu_subseccion;
                savingData.subseccion_nombre = subItem.subseccion_nombre;
                savingData.nombreImagen = [self getImageIconLoan:subItem.idu_subseccion];
                if ([subItem.subseccion_nombre isEqualToString:@"Mis Movimientos"]) {
                    if (![ModuleCheck checkModuleActive:20]) {
                        [loadSubSectionsArrray addObject:savingData];
                    }
                } else {
                    [loadSubSectionsArrray addObject:savingData];
                }
            }
            [_fondCollectionView reloadData];
        }
    } else {
        int subsCount = 4;
        if ([ModuleCheck checkModuleActive:20]) {
            subsCount = 3;
        }
        
        for(int i = 0; i<subsCount; i++) {
            SavingFund *savings = [[SavingFund alloc] init];
            if (i == 0) {
                savings.idu_seccion = 2;
                savings.subseccion_nombre = @"Retirar";
                savings.nombreImagen = [self getImageIconLoan:2];
            } else if (i == 1) {
                savings.idu_seccion = 3;
                savings.subseccion_nombre = @"Abonar";
                savings.nombreImagen = [self getImageIconLoan:3];
            } else if (i == 2) {
                savings.idu_seccion = 4;
                savings.subseccion_nombre = @"Ahorro adicional";
                savings.nombreImagen = [self getImageIconLoan:4];
            } else {
                savings.idu_seccion = 22;
                savings.subseccion_nombre = @"Mis Movimientos";
                savings.nombreImagen = [self getImageIconLoan:22];
            }
            [loadSubSectionsArrray addObject:savings];
        }
        
    }
}

#pragma mark - Error View

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_fondCollectionView setHidden:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    [_dataView setHidden:YES];
    [_dataView setUserInteractionEnabled:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_fondCollectionView setHidden:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
    [_dataView setHidden:NO];
    [_dataView setUserInteractionEnabled:YES];
}

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}

-(NSString*)getImageIconLoan:(int)IDLoan {
    NSString *imageName = @"";
    switch (IDLoan){
        case 2: imageName = @"icono_fondo_retiro";
        break;
        case 3: imageName = @"icono_fondo_Abono";
        break;
        case 4: imageName = @"icono_fondo_ahorroAdicional";
        break;
        case 22: imageName = @"icono_fondo_mis_movimientos";
        break;
    }
    return imageName;
}

#pragma mark - UICollectionView Delegate


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubSectionsArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"FondCell";
    LoansSavingFondCollectionViewCell * cell = [_fondCollectionView dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    SavingFund *savingData = loadSubSectionsArrray[indexPath.row];
    cell.fondImageView.image = [UIImage imageNamed:savingData.nombreImagen];
    cell.fondNameLabel.text = savingData.subseccion_nombre;
    [Styles setLabelDashboardCell:cell.fondNameLabel];
    cell.tag = savingData.idu_seccion;
    return cell;
}
 
//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    [collectionView setUserInteractionEnabled:NO];
    //SE HACE EL LLAMADO AL SERVICIO DE COLABORADOR EN CASA
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        SavingFund *savingData = loadSubSectionsArrray[indexPath.row];
        if (savingData.idu_seccion == 2) { // retiro
            if ([ModuleCheck checkModuleActive:0]) {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:0] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                WithdrawViewController *navigation = [[WithdrawViewController alloc]initWithNibName:@"WithdrawViewController" bundle:[NSBundle mainBundle]];
                navigation.margenString = _cmmlbl.text;
                navigation.ahorroString = _additionalSavingsMoneyLabel.text;
                [self.navigationController pushViewController:navigation animated:YES];
            }
        } else if (savingData.idu_seccion == 3) { // abono
            if ([ModuleCheck checkModuleActive:1]) {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:1] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                PayViewController *navigation = [[PayViewController alloc]initWithNibName:@"PayViewController" bundle:[NSBundle mainBundle]];
                navigation.margenCreditoString = _cmmlbl.text;
                navigation.ahorroString = _additionalSavingsMoneyLabel.text;
                navigation.fondoTrabajadorString = _workersFundMoneyLabel.text;
                navigation.fondoEmpresaString = _companyFundMoneyLabel.text;
                navigation.cuentaString = _currentAcconutMoneyLabel.text;
                [self.navigationController pushViewController:navigation animated:YES];
            }
        } else if (savingData.idu_seccion == 4) {//ahorro adicional
            if ([ModuleCheck checkModuleActive:2]) {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:2] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                AddiotonalSavingsViewController *navigation = [[AddiotonalSavingsViewController alloc]initWithNibName:@"AddiotonalSavingsViewController" bundle:[NSBundle mainBundle]];
                navigation.ahorroString = _additionalSavingsMoneyLabel.text;
                [self.navigationController pushViewController:navigation animated:YES];
            }
        } else {
            if ([ModuleCheck checkModuleActive:20]) {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:20] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                MyMovementsListViewController *navigation = [[MyMovementsListViewController alloc]initWithNibName:@"MyMovementsListViewController" bundle:[NSBundle mainBundle]];
                [self.navigationController pushViewController:navigation animated:YES];
            }
        }
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Error de conexión" andMessage:@"El contenido no pudo ser cargado. Oprime para intentar de nuevo." titleButton:@"Aceptar" setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [collectionView setUserInteractionEnabled:YES];
    });
}

@end

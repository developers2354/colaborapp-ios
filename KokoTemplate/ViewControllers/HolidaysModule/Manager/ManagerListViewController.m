//
//  ManagerListViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerListViewController.h"
#import "ManagerHolidaysWS.h"
#import "WorkersListTableViewCell.h"
#import "ManagerHolidayVO.h"
#import "ManagerCenterHolidayVO.h"
#import "ManagerWorkersDetailDaysViewController.h"
#define CELL_LIST_ID @"WorkerListCell"

@interface ManagerListViewController () <PushNavigationDelegate>{
    NSMutableArray*listItems;
    YBHud *hud;
    NSMutableArray*centerItems;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;

@property (weak, nonatomic) IBOutlet UIView *searchView;
@property (weak, nonatomic) IBOutlet UIButton *searchButton;
@property (weak, nonatomic) IBOutlet UITextField *searchTextField;
@property (weak, nonatomic) IBOutlet UITextForm *searchCenterTextField;
@property (weak, nonatomic) IBOutlet UITableView *workersTableView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic, assign) int centerNumber;
@property (nonatomic, copy, nullable) NSString *selectedDepartmentId;
@property UITapGestureRecognizer *tapperCenter;

@end

@implementation ManagerListViewController

//SOLICITUDES DE VACACIONES

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    listItems = [[NSMutableArray alloc] init];
    centerItems = [[NSMutableArray alloc] init];
    self.view.backgroundColor = [UIColor colorNamed:@"Vacaciones_Background_List"];
    _workersTableView.delegate = self;
    _workersTableView.dataSource = self;
    _workersTableView.tableFooterView = [[UIView alloc] init];
    _centerNumber = 0;
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    _tapperCenter = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperCenter setNumberOfTouchesRequired:1];
    _tapperCenter.cancelsTouchesInView = NO;
    [_searchCenterTextField addGestureRecognizer:_tapperCenter];
    _searchTextField.delegate = self;
    _searchTextField.returnKeyType = UIReturnKeyDone;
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
    [_searchTextField setText:@""];
    [self clearTextFieldValidation];
    [listItems removeAllObjects];
    [centerItems removeAllObjects];
    [_workersTableView reloadData];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

-(void)clearTextFieldValidation {
    [self.searchTextField.layer setBorderColor:[UIColor grayColor].CGColor];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)searchAction:(id)sender {
    if (![_searchTextField.text isEqualToString:@""]) {
       [self searchName];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones lista de solicitudes"];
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

#pragma mark - Styles

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
    _headerView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _headerView.layer.shadowOffset = CGSizeMake(0, 2);
    _headerView.layer.shadowOpacity = 0.12;
    _headerView.layer.shadowRadius = 4;

    _searchView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _searchView.layer.cornerRadius = 8;
    _searchView.layer.borderWidth = 1;
    _searchView.layer.borderColor = [UIColor colorWithRed:0.88f green:0.88f blue:0.88f alpha:1.0f].CGColor;
    _searchView.layer.shadowOpacity = 0;

    _workersTableView.backgroundColor = [UIColor colorNamed:@"Vacaciones_Background_List"];
    _workersTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];

    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return listItems.count;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row < (NSInteger)listItems.count) {
        ManagerHolidayVO *vo = listItems[indexPath.row];
        return vo.nom_estatus.length > 0 ? 86 : 62;
    }
    return 62;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.row withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    ManagerHolidayVO *holidayVO = listItems[indexPath.row];
    // Las solicitudes escaladas (RF27) no traen legalEntityId; se completa con /employee antes de navegar.
    if (holidayVO.personId.length == 0 || holidayVO.assignmentId.length == 0 || holidayVO.legalEntityId.length == 0) {
        [self completeIdsForWorker:holidayVO completion:^{
            [self pushDetailForWorker:holidayVO];
        }];
        return;
    }
    [self pushDetailForWorker:holidayVO];
}

-(void)pushDetailForWorker:(ManagerHolidayVO *)holidayVO {
    ManagerWorkersDetailDaysViewController *navigation = [[ManagerWorkersDetailDaysViewController alloc]initWithNibName:@"ManagerWorkersDetailDaysViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = holidayVO;
    [self.navigationController pushViewController:navigation animated:YES];
}

// Consulta /employee/{num_empleado} para obtener personId, assignmentId y legalEntityId del colaborador.
-(void)completeIdsForWorker:(ManagerHolidayVO *)holidayVO completion:(void(^)(void))completion {
    if (holidayVO.num_empleado <= 0) {
        [self showNewAlertWithImage:@"Atención" andMessage:@"No fue posible obtener la información del colaborador." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
        return;
    }
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSString *numEmpleado = [NSString stringWithFormat:@"%d", holidayVO.num_empleado];
    [ManagerHolidaysWS getHolidayRoleForEmployee:numEmpleado successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            id response = [[data objectForKey:@"data"] objectForKey:@"response"];
            if ([response isKindOfClass:[NSDictionary class]]) {
                holidayVO.personId      = [self safeStr:response[@"personId"]]      ?: @"";
                holidayVO.assignmentId  = [self safeStr:response[@"assignmentId"]]  ?: @"";
                holidayVO.assignmentNumber = [self safeStr:response[@"assignmentNumber"]] ?: @"";
                if (holidayVO.legalEntityId.length == 0) {
                    holidayVO.legalEntityId = [self safeStr:response[@"legalEntityId"]] ?: @"";
                }
            }
            if (holidayVO.personId.length == 0 || holidayVO.assignmentId.length == 0) {
                [self showNewAlertWithImage:@"Atención" andMessage:@"No fue posible obtener la información del colaborador." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
                return;
            }
            if (completion) completion();
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self showNewAlertWithImage:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
        });
    }];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"WorkersListTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    WorkersListTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[WorkersListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    ManagerHolidayVO *holidayVO = listItems[position];

    listCell.backgroundColor = [UIColor clearColor];
    listCell.contentView.backgroundColor = [UIColor clearColor];
    listCell.layer.shadowOpacity = 0;

    static NSInteger cardTag = 88882;
    static CGFloat topMargin = 10;
    UIView *cardView = [listCell.contentView viewWithTag:cardTag];
    if (!cardView) {
        cardView = [[UIView alloc] init];
        cardView.tag = cardTag;
        cardView.translatesAutoresizingMaskIntoConstraints = NO;
        cardView.backgroundColor = [UIColor colorNamed:@"Background body"];
        cardView.layer.cornerRadius = 6;
        cardView.layer.shadowColor = [UIColor blackColor].CGColor;
        cardView.layer.shadowOffset = CGSizeMake(0, 1);
        cardView.layer.shadowRadius = 2.0;
        cardView.layer.shadowOpacity = 0.1;
        cardView.layer.masksToBounds = NO;
        [listCell.contentView insertSubview:cardView atIndex:0];
        [NSLayoutConstraint activateConstraints:@[
            [cardView.leadingAnchor constraintEqualToAnchor:listCell.contentView.leadingAnchor],
            [cardView.trailingAnchor constraintEqualToAnchor:listCell.contentView.trailingAnchor],
            [cardView.topAnchor constraintEqualToAnchor:listCell.contentView.topAnchor constant:topMargin],
            [cardView.bottomAnchor constraintEqualToAnchor:listCell.contentView.bottomAnchor],
        ]];
    }

    BOOL hasStatus = holidayVO.nom_estatus.length > 0;
    CGFloat cardHeight = hasStatus ? 76 : 52;

    for (NSLayoutConstraint *c in listCell.contentView.constraints) {
        if (c.firstItem == listCell.workersProfileImage && c.firstAttribute == NSLayoutAttributeCenterY) {
            c.constant = topMargin / 2.0;
            break;
        }
    }

    listCell.workersNameLabel.text = [holidayVO.nom_empleado capitalizedString];
    listCell.workersNameLabel.font = [UIFont fontWithName:@"Circular-Bold" size:16];
    listCell.workersNameLabel.textColor = [UIColor colorNamed:@"Vacaciones_Text_Name"];

    listCell.statusLabel.text = holidayVO.nom_estatus;
    [listCell.statusLabel setHidden:!hasStatus];
    if (hasStatus) {
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:holidayVO.colorletra];
        listCell.statusLabel.textColor = [UIColor blackColor];
        listCell.statusLabel.clipsToBounds = YES;
        listCell.statusLabel.layer.cornerRadius = 11.5;
        NSUInteger statusLen = listCell.statusLabel.text.length;
        if (statusLen <= 9) {
            listCell.statusLabelWidthConstraint.constant = 80;
        } else if (statusLen <= 15) {
            listCell.statusLabelWidthConstraint.constant = 105;
        } else {
            listCell.statusLabelWidthConstraint.constant = 130;
        }
        listCell.workersNameTopConstraint.constant = topMargin + (cardHeight - 49) / 2.0;
    } else {
        listCell.workersNameTopConstraint.constant = topMargin + (cardHeight - 20) / 2.0;
    }

    [self bindPhotoForCell:listCell withVO:holidayVO];

    return listCell;
}

#pragma mark - Photo Loading

-(void)bindPhotoForCell:(WorkersListTableViewCell *)cell withVO:(ManagerHolidayVO *)vo {
    NSString *personId = vo.personId;
    if (personId.length == 0) {
        [cell.workersProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];
        return;
    }

    EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
    if (vo.fotoperfil.length > 0) {
        [cache storeBase64:vo.fotoperfil forPersonId:personId];
    }

    UIImage *cached = [cache cachedImageForPersonId:personId];
    if (cached) {
        [cell.workersProfileImage setImage:cached];
        return;
    }

    [cell.workersProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];
    __weak typeof(self) weakSelf = self;
    [cache imageForPersonId:personId completion:^(UIImage * _Nullable image) {
        if (!image) return;
        typeof(self) strongSelf = weakSelf;
        if (!strongSelf) return;
        for (UITableViewCell *visibleCell in strongSelf->_workersTableView.visibleCells) {
            NSIndexPath *ip = [strongSelf->_workersTableView indexPathForCell:visibleCell];
            if (!ip || ip.row >= (NSInteger)strongSelf->listItems.count) continue;
            ManagerHolidayVO *item = strongSelf->listItems[ip.row];
            if ([item.personId isEqualToString:personId]) {
                WorkersListTableViewCell *wCell = (WorkersListTableViewCell *)visibleCell;
                [wCell.workersProfileImage setImage:image];
            }
        }
    }];
}

#pragma mark - WS

-(NSString *)holidayManagerPersonId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
}

-(NSString *)holidayManagerAssignmentId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"] ?: @"");
}

-(NSString *)safeStr:(id)val {
    if (!val || val == [NSNull null]) return nil;
    if ([val isKindOfClass:[NSString class]]) return (NSString *)val;
    return [NSString stringWithFormat:@"%@", val];
}

-(id)safeObj:(id)val {
    if (!val || val == [NSNull null]) return nil;
    return val;
}

//LLAMADA AL SERVICIO
-(void)startService {
    NSString *personId = [self holidayManagerPersonId];
    NSString *assignmentId = [self holidayManagerAssignmentId];
    [ManagerHolidaysWS getDepartmentsWithPersonId:personId assignmentId:assignmentId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([meta.status isEqualToString:@"ERROR"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    [self backNavigation];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            NSDictionary *response = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSArray *centros = response[@"centros"];
            NSMutableArray *resultCentersArray = [[NSMutableArray alloc] init];
            if (centros.count > 0) {
                for (int i = 0; i < (int)centros.count; i++) {
                    ManagerHolidayVO *vo = [Parser tryParseData:centros[i] toObjectOfClass:[ManagerHolidayVO class]];
                    [resultCentersArray addObject:vo];
                    if (i == 0) {
                        _searchCenterTextField.text = [vo.nom_centro uppercaseString];
                        _centerNumber = (int)vo.num_centro;
                    }
                }
                centerItems = resultCentersArray;
                if (centerItems.count == 1) {
                    _searchCenterTextField.userInteractionEnabled = NO;
                    [_tapperCenter setEnabled:NO];
                }
            }
            NSString *clv = [NSString stringWithFormat:@"%@", response[@"clv_mensaje"]];
            if ([clv isEqualToString:@"1"]) {
                [hud dismiss];
                NSString *message = [Utils messageOrDefault:response[@"des_mensaje"] fallback:@"No hay información disponible en este momento, intente más tarde"];
                [self showNewAlertWithImage:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
                return;
            }
            NSString *managerId = [self holidayManagerPersonId];
            [self loadTeamDataWithManagerId:managerId departmentId:nil query:nil];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self backNavigation];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

// GET /team/data del centro (o del gerente) y, si hay texto, filtrado por nombre o número (query).
// Con managerId se manda su assignmentId para que vengan también las solicitudes escaladas al N+2 (RF27).
-(void)loadTeamDataWithManagerId:(NSString *)managerId departmentId:(NSString *)departmentId query:(NSString *)query {
    NSString *assignmentId = departmentId.length > 0 ? nil : [self holidayManagerAssignmentId];
    [ManagerHolidaysWS getTeamDataWithManagerId:managerId assignmentId:assignmentId departmentId:departmentId month:0 year:0 query:query limit:500 successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self parseAndShowCollaborators:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self backNavigation];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)parseAndShowCollaborators:(id)data {
    id response = [[data objectForKey:@"data"] objectForKey:@"response"];
    NSArray *employeesArray = nil;

    if ([response isKindOfClass:[NSArray class]]) {
        employeesArray = (NSArray *)response;
    } else if ([response isKindOfClass:[NSDictionary class]]) {
        NSString *clv = [NSString stringWithFormat:@"%@", [(NSDictionary *)response objectForKey:@"clv_mensaje"]];
        if ([clv isEqualToString:@"1"]) {
            [hud dismiss];
            [self showNewAlertWithImage:@"Atención" andMessage:[Utils messageOrDefault:[(NSDictionary *)response objectForKey:@"des_mensaje"] fallback:@"No hay información disponible en este momento, intente más tarde"] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
            return;
        }
        employeesArray = [(NSDictionary *)response objectForKey:@"empleados"];
    }

    // RF27: nadie ve (ni autoriza) su propia solicitud; la de un suplente se escala al N+2.
    NSString *ownPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    NSMutableArray *results = [[NSMutableArray alloc] init];
    for (NSDictionary *emp in employeesArray) {
        if (ownPersonId.length > 0 && [[self safeStr:emp[@"personId"]] isEqualToString:ownPersonId]) continue;
        ManagerHolidayVO *vo = [[ManagerHolidayVO alloc] init];
        vo.nom_empleado  = [self safeStr:emp[@"displayName"]]  ?: [self safeStr:emp[@"nom_empleado"]]  ?: @"";
        id workerNumRaw  = [self safeObj:emp[@"workerNumber"]] ?: [self safeObj:emp[@"num_empleado"]];
        vo.num_empleado  = workerNumRaw ? [[NSString stringWithFormat:@"%@", workerNumRaw] intValue] : 0;
        vo.fotoperfil    = [self safeStr:emp[@"photo"]]        ?: [self safeStr:emp[@"fotoperfil"]]    ?: @"";
        vo.color         = [self safeStr:emp[@"colorAlerta"]]  ?: [self safeStr:emp[@"color"]]         ?: @"";
        vo.colorletra    = [self safeStr:emp[@"colorLetra"]]   ?: [self safeStr:emp[@"colorletra"]]    ?: @"";
        vo.nom_estatus   = [self safeStr:emp[@"nomEstatus"]]   ?: [self safeStr:emp[@"nom_estatus"]]   ?: [self safeStr:emp[@"status"]] ?: @"";
        vo.personId      = [self safeStr:emp[@"personId"]]     ?: [self safeStr:emp[@"personNumber"]]  ?: @"";
        vo.assignmentId  = [self safeStr:emp[@"assignmentId"]] ?: [self safeStr:emp[@"assignmentNumber"]] ?: @"";
        vo.assignmentNumber = [self safeStr:emp[@"assignmentNumber"]] ?: @"";
        vo.legalEntityId = [self safeStr:emp[@"legalEntityId"]] ?: @"";
        [results addObject:vo];
    }
    listItems = results;
    [_workersTableView reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)backNavigation {
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu) {
        LogOutHelper *navigation = [[LogOutHelper alloc] init];
        [navigation backNavigationForMenu:self.navigationController];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

-(void) showNewAlertWithImage:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel{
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
        UIFont *font = alert.lblMessage.font;
        alert.lblMessageHeightCheck.constant = 51;
        if (IS_IPHONE_5) {
            alert.lblMessage.font = [font fontWithSize:12];
        } else {
            alert.lblMessage.font = [font fontWithSize:14];
        }
        alert.lblMessage.text = message;
        [alert titleHidden];
        [alert.alertImage setImage:[UIImage imageNamed: @"icnError"]];
        [hud dismiss];
    });
}

- (void)searchName {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [listItems removeAllObjects];
    [_workersTableView reloadData];
    NSString *searchText = _searchTextField.text ?: @"";
    NSString *managerId = _selectedDepartmentId.length > 0 ? nil : [self holidayManagerPersonId];
    [self loadTeamDataWithManagerId:managerId departmentId:_selectedDepartmentId query:searchText];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
        [self openOptions:1 andMessage:centerItems];
    }];
    [handle handleSingleTap:sender];
}

-(void) openOptions:(int)idType andMessage:(NSMutableArray*)arrayData {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = arrayData;
        alert.idType = idType;
        alert.fromManagerList = YES;
        alert.delegate = self;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

-(void)getOption:(NSString*)option idType:(int)idType; {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [listItems removeAllObjects];
    [_workersTableView reloadData];
    _centerNumber = idType;
    _selectedDepartmentId = nil;
    NSString *managerId = [self holidayManagerPersonId];
    if ([option.uppercaseString containsString:@"TODOS"]) {
        _searchCenterTextField.text = @"TODOS";
        [self loadTeamDataWithManagerId:managerId departmentId:nil query:nil];
    } else {
        // option format: "<num_centro> <nom_centro>" — extract num_centro as long long
        NSArray *parts = [option componentsSeparatedByString:@" "];
        long long numCentro = [parts.firstObject longLongValue];
        if (numCentro > 0) {
            NSString *nomCentro = parts.count > 1 ? [[parts subarrayWithRange:NSMakeRange(1, parts.count - 1)] componentsJoinedByString:@" "] : option;
            _searchCenterTextField.text = [nomCentro uppercaseString];
            _selectedDepartmentId = [NSString stringWithFormat:@"%lld", numCentro];
            [self loadTeamDataWithManagerId:nil departmentId:_selectedDepartmentId query:nil];
        } else {
            _searchCenterTextField.text = [option uppercaseString];
            [self loadTeamDataWithManagerId:managerId departmentId:nil query:nil];
        }
    }
}

//DELEGADOS DE TEXTFIELD

-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField.returnKeyType != UIReturnKeyNext) {
        [textField resignFirstResponder];
        if (![_searchTextField.text isEqualToString:@""]) {
           [self searchName];
        }
    }
    return NO;
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        } else {
            if (string.length == 0) {
                if (textField.text.length == 1) {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [textField resignFirstResponder];
                    });
                    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                    [hud showInView:self.view animated:YES];
                    [self startService];
                }
               return YES;
            }
        }
    }
    return YES;
}

@end

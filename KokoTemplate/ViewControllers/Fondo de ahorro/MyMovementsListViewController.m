//
//  MyMovementsListViewController.m
//  KokoTemplate
//
//  Created by Sergio on 21/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "MyMovementsListViewController.h"
#import "LoansSavingFoundFacade.h"
#import "MyMovementsVO.h"
#import "MyMovementsTableViewCell.h"
#import "MyMovementsDetailViewController.h"
#import "AlertMovementsViewController.h"

#define CELL_LIST_ID @"MyMovementsCell"

@interface MyMovementsListViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray *movementsArray;
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UITableView *movementsTableView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation MyMovementsListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    movementsArray = [[NSMutableArray alloc] init];
    _movementsTableView.delegate = self;
    _movementsTableView.dataSource = self;
    _movementsTableView.tableFooterView = [[UIView alloc] init];
    _movementsTableView.rowHeight = UITableViewAutomaticDimension;
    _movementsTableView.estimatedRowHeight = 85.0;
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer sendVisits:@"9" access:@"32"];
    [self startService];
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
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - IBAction

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro mis movimientos lista"];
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
-(void)startService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [LoansSavingFoundFacade myMovementsService:idUser successBlock:^(id data) {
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
                    UserVO *user = [SimplePersistance GetUserInfo];
                    if(user.beneficiosDesdeMenu) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation backNavigationForMenu:self.navigationController];
                    }else{
                        [self.navigationController popViewControllerAnimated:YES];
                    }
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"clv_clave"]];
            if ([clv isEqualToString:@"00"]) {
                [hud dismiss];
                NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^{
                    [self.navigationController popViewControllerAnimated:YES];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                NSMutableArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datos"];
                if ([clv isEqualToString:@"01"]) {
                    NSString *message = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                    [self showAlertBig:@"Alerta" message:message setAcceptBlock:nil];
                }
                NSMutableArray *resultsServices = [[NSMutableArray alloc] init];
                for(int i=0;i<result.count;i++) {
                    MyMovementsVO *movementsVO = [[MyMovementsVO alloc] init];
                    movementsVO = [Parser tryParseData:result[i] toObjectOfClass:[MyMovementsVO class]];
                    movementsVO.folio = 0;
                    NSString *valueFolio = [NSString stringWithFormat:@"%@", [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datos"][i] objectForKey:@"folio"]];
                    movementsVO.folio = [valueFolio doubleValue];
                    [resultsServices addObject:movementsVO];
                }
                movementsArray = resultsServices;
                [_movementsTableView reloadData];
                [hud dismiss];
            }
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self showPrintsAlert:@"Alerta" message:@"Servicio no disponible en este momento, intente más tarde" setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
    }];
}


#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return movementsArray.count;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _movementsTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    MyMovementsDetailViewController *navigation = [[MyMovementsDetailViewController alloc]initWithNibName:@"MyMovementsDetailViewController" bundle:[NSBundle mainBundle]];
    navigation.movementsVO = movementsArray[indexPath.section]; 
    [self.navigationController pushViewController:navigation animated:YES];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"MyMovementsTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    MyMovementsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    MyMovementsVO *movementsVO = movementsArray[position];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.decriptionTextView.text = movementsVO.concepto;
    [cell.decriptionTextView setUserInteractionEnabled:NO];
    double value = (double)movementsVO.importe / 100;
    cell.amountMovementLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:value]];
    cell.dateMovementLabel.text = movementsVO.fecha;
    NSString *textSize = [NSString stringWithFormat:@"%@", movementsVO.concepto];
    textSize = [textSize stringByReplacingOccurrencesOfString:@" " withString:@""];
    return cell;
}

- (NSString*)formatValue:(double)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    [formatter setMinimumFractionDigits:2];
    NSString *totalValue = [NSString stringWithFormat:@"%.02f", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
    return [formatter stringFromNumber:number];
}

#pragma mark - Show Alert

-(void) showPrintsAlert:(NSString*)title message:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertViewController *alertPrint = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint setCancelBlock:cancel];
        alertPrint.newStyle = YES;
        alertPrint.lblTitle.text = title;
        alertPrint.lblMessage.text = message;
        UIFont *font = alertPrint.lblMessage.font;
        if (IS_IPHONE_5) {
            alertPrint.lblMessage.font = [font fontWithSize:13];
        } else {
            alertPrint.lblMessage.font = [font fontWithSize:15];
        }
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint buttonCancelHidden];
        [alertPrint imageHidden];
        [hud dismiss];
    });
}

-(void) showAlertBig:(NSString*)title message:(NSString*)message setAcceptBlock:(void(^)(void))accept {
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertMovementsViewController *alertPrint = [[AlertMovementsViewController alloc] initWithNibName:@"AlertMovementsViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        alertPrint.titleLabel.text = title;
        alertPrint.contentLabel.text = message;
        UIFont *font = alertPrint.contentLabel.font;
        if (IS_IPHONE_5) {
            alertPrint.contentLabel.font = [font fontWithSize:13];
        } else {
            alertPrint.contentLabel.font = [font fontWithSize:15];
        }
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [hud dismiss];
    });
}

@end

//
//  LetterDetailViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LetterDetailViewController.h"
#import "SonNameViewController.h"
#import "LetterSendViewController.h"
#import "LetterDetailWSFacade.h"
#import "LetterDetailOptionsVO.h"
#import "WorkTimeViewController.h"
#import "HolidaysViewController.h"
#define CELL_LIST_ID @"IconCell"

@interface LetterDetailViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray*sonsArray;
    NSMutableDictionary*foodDict;
    NSMutableDictionary*timeDict;
    NSMutableDictionary*sectionDict;
    NSMutableDictionary*daysDict;
    NSIndexPath *currentIndexPath;
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UILabel *nameLetterType;
@property (weak, nonatomic) IBOutlet UITableView *letterOptionsTableView;
@property (weak, nonatomic) IBOutlet UILabel *infoLabel;
@property (weak, nonatomic) IBOutlet UIView *buttonView;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;

@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation LetterDetailViewController

//OPCIONES DE CARTA LABORAL

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    _letterOptionsTableView.delegate = self;
    _letterOptionsTableView.dataSource = self;
    _letterOptionsTableView.tableFooterView = [[UIView alloc] init];
    _nextButton.layer.cornerRadius = 20;
    _nameLetterType.text = _titleHeaderLabel;
    sonsArray = [[NSMutableArray alloc] init];
    foodDict = [[NSMutableDictionary alloc] init];
    timeDict = [[NSMutableDictionary alloc] init];
    sectionDict = [[NSMutableDictionary alloc] init];
    daysDict = [[NSMutableDictionary alloc] init];
    [self connected];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated {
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
    if (currentIndexPath != nil) {
        EmploymentLettersIconTableViewCell *cell = (EmploymentLettersIconTableViewCell *)[_letterOptionsTableView cellForRowAtIndexPath: currentIndexPath];
        LetterDetailOptionsVO *option = _menuItems[currentIndexPath.section];
        int iduValue = option.idu_datoscartas;
        if ((iduValue == 16 && _tipoCarta == 6) && sonsArray.count == 0) {
            option.idu_defaultdatoscarta = 0;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        } else if ((iduValue == 15 && _tipoCarta == 6) && daysDict.count == 0) {
            option.idu_defaultdatoscarta = 0;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        } else if ((iduValue == 12 && _tipoCarta == 6) && timeDict.count == 0) {
            option.idu_defaultdatoscarta = 0;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        }
    } else {
        currentIndexPath = nil;
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _letterOptionsTableView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.11f].CGColor;
    _letterOptionsTableView.layer.shadowOffset = CGSizeMake(3, 4);
    _letterOptionsTableView.layer.shadowOpacity = 1;
    _letterOptionsTableView.layer.shadowRadius = 10;
}

#pragma mark - Table View Delegate
//DELEGADO DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return _menuItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 47;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _letterOptionsTableView.frame.size.width, 1.0)];

   // viewHeader.backgroundColor = [UIColor clearColor];

    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"EmploymentLettersIconTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    EmploymentLettersIconTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[EmploymentLettersIconTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    LetterDetailOptionsVO *option = _menuItems[position];
    int iduValue = option.idu_datoscartas;
    listCell.selectCellLabel.text = option.nom_datoscartas;
    listCell.delegate = self;
    listCell.tapView.tag = position;
    if (position == _menuItems.count - 1) {
        [listCell.lineView setHidden:YES];
    } else {
        [listCell.lineView setHidden:NO];
    }
    if (option.idu_defaultdatoscarta == 1) {
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
       // listCell.backgroundColor = [UIColor colorWithRed:242.0f/255.0f green:242.0f/255.0f blue:242.0f / 255.0f alpha:0.20f];
        if ((iduValue == 16 || iduValue == 15 || iduValue == 12) && _tipoCarta == 6) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            //listCell.backgroundColor = [UIColor whiteColor];
        }
    } else if (option.idu_defaultdatoscarta == 0) {
        NSLog(@"El valor de idu es: %@", option.nom_datoscartas);
        NSLog(@"El valor de idu es: %d", iduValue);
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
       // listCell.backgroundColor = [UIColor whiteColor];
    }
    
    if (option.idu_defaultdatoscarta == 1 && option.opc_estatus == 0) {

        // Si es Carta 6, aplicamos las excepciones de hijos/tiempo/días
        if (option.idu_defaultdatoscarta == 1 && _tipoCarta == 6) {
            BOOL cumpleExcepcion = NO;
            if (iduValue == 16 && sonsArray.count > 0) cumpleExcepcion = YES;
            else if (iduValue == 12 && timeDict.count > 0) cumpleExcepcion = YES;
            else if (iduValue == 15 && daysDict.count > 0) cumpleExcepcion = YES;
            
            if (cumpleExcepcion) {
                listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                [listCell setUserInteractionEnabled:YES];
            } else {
                // Si es Carta 6 y no cumple, se queda en NoSeleccionado pero bloqueado
                [listCell setUserInteractionEnabled:NO];
                listCell.selectCellImage.image = [UIImage imageNamed:@"Disabled"];
            }
        }
        else {
            // PARA CARTAS 1, 2, etc. (Como Sueldo)
            // Si el estatus es 0, lo bloqueamos físicamente,
            // pero NO le cambiamos la imagen de selección que pusimos arriba.
            [listCell setUserInteractionEnabled:NO];
            // Opcional: bajarle el alpha para que se vea "desactivado" sin quitar el icono
            [listCell.contentView setAlpha:0.5];
        }
        
    } else {
        // Si el estatus es 1, siempre habilitamos la celda
        [listCell setUserInteractionEnabled:YES];
        [listCell.contentView setAlpha:1.0];
    }
    
    return listCell;
}

- (void)selectImage:(int)indexSelect {
    LetterDetailOptionsVO *option = _menuItems[indexSelect];
    NSIndexPath *path = [NSIndexPath indexPathForRow:0 inSection:indexSelect];
    EmploymentLettersIconTableViewCell *cell = (EmploymentLettersIconTableViewCell *)[_letterOptionsTableView cellForRowAtIndexPath: path];
    if (option.idu_defaultdatoscarta == 1) {
        option.idu_defaultdatoscarta = 0;
        [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        if (_tipoCarta == 6) {
            [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
            if (option.idu_datoscartas == 16) {
                [sonsArray removeAllObjects];
            } else if (option.idu_datoscartas == 15) {
                [daysDict removeAllObjects];
            } else if (option.idu_datoscartas == 12) {
                [sectionDict removeAllObjects];
                [timeDict removeAllObjects];
                [foodDict removeAllObjects];
            }
        } else {
            [_optionsData setValue:[NSString stringWithFormat:@"%d", option.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        }
        cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        return;
    } else if (option.idu_defaultdatoscarta == 0) {
        option.idu_defaultdatoscarta = 1;
        [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        [_optionsData setValue:[NSString stringWithFormat:@"%d", option.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
    }
    
    int iduValue = option.idu_datoscartas;
    if (iduValue == 16 && _tipoCarta == 6) {
        option.idu_defaultdatoscarta = 1;
        [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        [_optionsData setValue:[NSString stringWithFormat:@"%d", option.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        SonNameViewController *sonNameNavigation = [[SonNameViewController alloc]initWithNibName:@"SonNameViewController" bundle:[NSBundle mainBundle]];
        sonNameNavigation.options = _optionsData;
        sonNameNavigation.letterName = _titleHeaderLabel;
        sonNameNavigation.letterType = [NSString stringWithFormat:@"%d", _tipoCarta];
        sonNameNavigation.kinderOptions = _kinderGartenItems;
        sonNameNavigation.workOptions = _workTimeItems;
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        sonNameNavigation.delegate = self;
        currentIndexPath = path;
        [self.navigationController pushViewController:sonNameNavigation animated:YES];
    } else if (iduValue == 15 && _tipoCarta == 6) {
        option.idu_defaultdatoscarta = 1;
        [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        [_optionsData setValue:[NSString stringWithFormat:@"%d", option.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        HolidaysViewController *holidayNavigation = [[HolidaysViewController alloc]initWithNibName:@"HolidaysViewController" bundle:[NSBundle mainBundle]];
        holidayNavigation.options = _optionsData;
        holidayNavigation.letterType = [NSString stringWithFormat:@"%d", _tipoCarta];
        holidayNavigation.letterName = _titleHeaderLabel;
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        holidayNavigation.delegate = self;
        currentIndexPath = path;
        [self.navigationController pushViewController:holidayNavigation animated:YES];
    } else if (iduValue == 12 && _tipoCarta == 6) {
        option.idu_defaultdatoscarta = 1;
        [_optionsData removeObjectForKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        [_optionsData setValue:[NSString stringWithFormat:@"%d", option.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", option.idu_datoscartas]];
        WorkTimeViewController *workNavigation = [[WorkTimeViewController alloc]initWithNibName:@"WorkTimeViewController" bundle:[NSBundle mainBundle]];
        workNavigation.options = _optionsData;
        workNavigation.workOptions = _workTimeItems;
        workNavigation.letterType = [NSString stringWithFormat:@"%d", _tipoCarta];
        workNavigation.letterName = _titleHeaderLabel;
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        workNavigation.delegate = self;
        currentIndexPath = path;
        [self.navigationController pushViewController:workNavigation animated:YES];
    }
}

#pragma mark - IBActions

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

//Se envia al detalle de alerta o si es guarderia a la pantalla de nombre hijos
- (IBAction)nextAction:(id)sender {
    if (_tipoCarta == 6 && sonsArray.count == 0) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"¡Atención!" andMessage:@"Selecciona el nombre de tus hijos" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    } else {
        NSString *checkBLockSello = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_SELLO"]];
        if ([checkBLockSello containsString:@"NO"]) {
            [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"¡Atención!" andMessage:_message setAcceptBlock:^{
                [self sendOptions:YES];
            } andSetCancel:^{
                [self sendOptions:NO];
            } itsCancelAction:YES] animated:YES completion:nil];
        }else{
            [self sendOptions:NO];
        }
    }
}

- (IBAction)reloadAction:(id)sender {
     [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales detalle"];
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
        [self hideErrorView];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [_letterOptionsTableView reloadData];
        });
//        [self setData];
    } else {
        [self showErrorView];
    }
}
#pragma mark - Error View

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    [_infoLabel setHidden:YES];
    [_buttonView setHidden:YES];
    [_letterOptionsTableView setHidden:YES];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
    [_infoLabel setHidden:NO];
    [_buttonView setHidden:NO];
    [_letterOptionsTableView setHidden:NO];
}

-(void)sendOptions:(BOOL)seal {
    [_optionsData removeObjectForKey:@"sello"];
    if (seal) {
        [_optionsData setObject:@"1" forKey:@"sello"];
    } else {
        [_optionsData setObject:@"0" forKey:@"sello"];
    }
    LetterSendViewController *letterSendNavigation = [[LetterSendViewController alloc]initWithNibName:@"LetterSendViewController" bundle:[NSBundle mainBundle]];
    letterSendNavigation.letterName = _titleHeaderLabel;
    
    letterSendNavigation.letterType = [NSString stringWithFormat:@"%d", _tipoCarta];
    letterSendNavigation.options = _optionsData;
    if (_tipoCarta == 6) {
        letterSendNavigation.kinderOptions = sonsArray;
        letterSendNavigation.optionsDataFood = foodDict;
        letterSendNavigation.optionsDataWorkTime = timeDict;
        letterSendNavigation.optionsHolydayDays = daysDict;
        letterSendNavigation.optionsDataSection = sectionDict;
    }
    [self.navigationController pushViewController:letterSendNavigation animated:YES];
}

#pragma mark - Delegates

-(void)sonsArray:(NSMutableArray *)sons {
    [sonsArray removeAllObjects];
    sonsArray = sons;
}

- (void)foodArray:(NSMutableDictionary *)food {
    [foodDict removeAllObjects];
    foodDict = food;
}

- (void)timeArray:(NSMutableDictionary *)time {
    [timeDict removeAllObjects];
    timeDict = time;
}

- (void)sectionArray:(NSMutableDictionary *)section {
    [sectionDict removeAllObjects];
    sectionDict = section;
}

- (void)holidaysArray:(NSMutableDictionary *)days {
    [daysDict removeAllObjects];
    daysDict = days;
}

@end

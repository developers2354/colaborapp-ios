//
//  GasolinaNewViewController.m
//  KokoTemplate
//
//  Created by Sergio on 10/4/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "GasolinaNewViewController.h"
#import "GasNewWSFacade.h"
#import "GasUnidadTableViewCell.h"
#import "GasInfoTableViewCell.h"
#import "GasInfoDetailTableViewCell.h"
#import "GasUnidadDetailTableViewCell.h"
#import "GasNewCompleteTableViewCell.h"
#import "Colaborador.h"
@interface GasolinaNewViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    UIDocumentInteractionController *docController;
    NSIndexPath *currentIndexPath;
    NSMutableArray *datosGasolina;
    NSMutableArray *heightGasolina;
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UILabel *monthLabel;
@property (weak, nonatomic) IBOutlet UILabel *subTotalLabel;
@property (weak, nonatomic) IBOutlet UILabel *factorLabel;
@property (weak, nonatomic) IBOutlet UILabel *addtionalSavingLabel;
@property (weak, nonatomic) IBOutlet UITableView *monthDetailTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (nonatomic, assign) NSInteger selectCell;
@property (nonatomic, assign) NSInteger infoHeader;
@property (nonatomic, assign) BOOL selectOn;
@property (nonatomic, assign) BOOL selectHeaderOn;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (nonatomic, assign) BOOL selectDetailOn;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation GasolinaNewViewController
@synthesize receiptData;
@synthesize payrollData;

//DETALLE DE COMPROBANTE DE GASOLINA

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
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _infoHeader = 2;
    _monthDetailTableView.delegate = self;
    _monthDetailTableView.dataSource = self;
    _monthDetailTableView.tableFooterView = [[UIView alloc] init];
    [_monthDetailTableView registerNib:[UINib nibWithNibName:@"GasUnidadTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"gasUnitTableViewCell"];
    [_monthDetailTableView registerNib:[UINib nibWithNibName:@"GasInfoTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"gasInfoHeaderCell"];
    [_monthDetailTableView registerNib:[UINib nibWithNibName:@"GasNewCompleteTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"gasCompleteCell"];
    datosGasolina = [[NSMutableArray alloc] init];
    heightGasolina = [[NSMutableArray alloc] init];
    UserVO *user = [SimplePersistance GetUserInfo];
    Colaborador *colaborador = [Colaborador sharedInstance];
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , user.cliente]; 
    request.correo = [NSString stringWithFormat:@"%@", colaborador.email];
    request.solicitud = [NSNumber numberWithInt:2];
    request.opcionEnvio = @"0";
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    NSString *fixdate = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[2], reversedArray[1], reversedArray[0]];
    NSString *date = [self dateString:fixdate onlyMonth:YES];
    _monthLabel.text = date;
    request.datos = [[NSMutableDictionary alloc] init];
    
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        [self payrollDetailOnSuccess:data];
    } errorBlock:^(id error){
        //NSLog(@"%@", error);
    }];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - WS Responses
//LLAMADO SERVICIO
-(void) payrollDetailOnSuccess:(id) data {
    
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
        NSMutableArray *parsedArray = [[NSMutableArray alloc] init];
        NSMutableArray *unitArray = [[NSMutableArray alloc] init];
        NSArray *dataArray = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosgasolina"][0];
        NSNumber *unidad;
        if(dataArray.count > 0) {
            for(int i = 0; i < dataArray.count;i++){
                FechaGasolinaVO *unit = [Parser tryParseData:dataArray[i] toObjectOfClass:[FechaGasolinaVO class]];
                [unitArray addObject:unit.unidad];
                [parsedArray addObject:unit];
            }
            for(int i = 0; i < dataArray.count;i++){
                FechaGasolinaVO *importeTotal = [Parser tryParseData:dataArray[i] toObjectOfClass:[FechaGasolinaVO class]];
                _subTotalLabel.text = importeTotal.total2;
                _factorLabel.text = importeTotal.factor2;
                _addtionalSavingLabel.text = importeTotal.retencion2;
            }
            
            for(int i = 0; i < unitArray.count;i++) {
                FechaGasolinaVO *unitCount = [Parser tryParseData:dataArray[i] toObjectOfClass:[FechaGasolinaVO class]];
                if (unitArray[i] == unitCount.unidad) {
                } else {
                    _infoHeader = _infoHeader++;
                }
            }
            datosGasolina = parsedArray;
        }
        
        [_monthDetailTableView reloadData];
        [hud dismissAnimated:YES];
    }
}

#pragma mark - UITableViewDelegate
//DELEGADOS DE TABLEVIEW

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0 && _selectOn == YES && _selectHeaderOn == YES) {
        return 1;
    } else {
        return datosGasolina.count + _infoHeader;
    }
    
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    // Return the number of sections.
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row ==  0 && _selectOn == YES && _selectHeaderOn == YES) {
        return 44;
    } else if (indexPath.row == _selectCell && _selectOn == YES) {
        return 213;
    } else {
        return 44;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIDentifier = @"";
    if (datosGasolina.count > 0) {
        if (indexPath.row == 0) {
            FechaGasolinaVO* gasolinaVale = [datosGasolina objectAtIndex:indexPath.row];
            cellIDentifier = @"gasUnitTableViewCell";
            GasUnidadTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            cell.unitLabel.text = [NSString stringWithFormat:@"Unidad: %@", gasolinaVale.unidad];
            return cell;
        } else if (indexPath.row == 1) {
            cellIDentifier = @"gasInfoHeaderCell";
            GasInfoTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            [cell setHidden:NO];
            [cell setUserInteractionEnabled:NO];
            return cell;
        } else {
            FechaGasolinaVO* gasolinaVale = [datosGasolina objectAtIndex:indexPath.row -2];
            cellIDentifier = @"gasCompleteCell";
            GasNewCompleteTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            cell.ticketNumberLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.valen];
            cell.ticketDateNumberLabel.text = [self dateString:gasolinaVale.fecha_vale onlyMonth:NO];
            cell.totalValueLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.importe2];
            
            cell.provedoorAmmountLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.nombreproveedor];
            cell.facturaAmmountLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.factura];
            cell.ciudadNamLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.iniciales];
            cell.dateLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.fecha_vale2];
            cell.importeAmmountLabel.text = [NSString stringWithFormat:@"%@", gasolinaVale.importe2];
            
            return cell;
        }
    } else {
        cellIDentifier = @"gasInfoHeaderCell";
        GasInfoTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        [cell setHidden:YES];
        return cell;
    }

}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        
        if (_selectDetailOn == YES) {
            _selectDetailOn = NO;
            GasNewCompleteTableViewCell *cell = (GasNewCompleteTableViewCell *)[_monthDetailTableView cellForRowAtIndexPath: currentIndexPath];
            _selectOn = NO;
            NSInteger row = currentIndexPath.row;
            _selectCell = row;
            [_monthDetailTableView beginUpdates];
            [cell.gasDetailView setHidden:YES];
            [cell.arrowImage setImage:[UIImage imageNamed: @"icnArrowDown"]];
            [_monthDetailTableView endUpdates];
        }
        if (_selectOn) {
            _selectOn = NO;
            _selectHeaderOn = NO;
        } else {
            _selectOn = !_selectOn;
            _selectHeaderOn = YES;
        }
        NSInteger rowNew = indexPath.row;
        _selectCell = rowNew;
        [_monthDetailTableView reloadData];
        
    } else {
        
        if (currentIndexPath.row == indexPath.row && _selectOn == YES) {
            GasNewCompleteTableViewCell *cell = (GasNewCompleteTableViewCell *)[_monthDetailTableView cellForRowAtIndexPath: indexPath];
            _selectOn = NO;
            [_monthDetailTableView beginUpdates];
            [cell.arrowImage setImage:[UIImage imageNamed: @"icnArrowDown"]];
            [cell.gasDetailView setHidden:YES];
            [_monthDetailTableView endUpdates];
        } else {
            _selectDetailOn = YES;
            if (_selectOn == YES) {
                GasNewCompleteTableViewCell *cell = (GasNewCompleteTableViewCell *)[_monthDetailTableView cellForRowAtIndexPath: currentIndexPath];
                _selectOn = NO;
                NSInteger row = currentIndexPath.row;
                _selectCell = row;
                [_monthDetailTableView beginUpdates];
                [cell.gasDetailView setHidden:YES];
                [cell.arrowImage setImage:[UIImage imageNamed: @"icnArrowDown"]];
                [_monthDetailTableView endUpdates];
                GasNewCompleteTableViewCell *cellNew = (GasNewCompleteTableViewCell *)[_monthDetailTableView cellForRowAtIndexPath: indexPath];
                currentIndexPath = indexPath;
                _selectOn = !_selectOn;
                NSInteger rowNew = indexPath.row;
                _selectCell = rowNew;
                [_monthDetailTableView beginUpdates];
                [cellNew.gasDetailView setHidden:NO];
                [cellNew.arrowImage setImage:[UIImage imageNamed: @"icnArrowUp"]];
                [_monthDetailTableView endUpdates];
            } else {
                GasNewCompleteTableViewCell *cell = (GasNewCompleteTableViewCell *)[_monthDetailTableView cellForRowAtIndexPath: indexPath];
                currentIndexPath = indexPath;
                _selectOn = !_selectOn;
                NSInteger row = indexPath.row;
                _selectCell = row;
                [_monthDetailTableView beginUpdates];
                [cell.gasDetailView setHidden:NO];
                [cell.arrowImage setImage:[UIImage imageNamed: @"icnArrowUp"]];
                [_monthDetailTableView endUpdates];
            }
        }
    }
}

//METODOS PARA ENVIAR POR CORREO COMPROBANTE DE GASOLINA

-(void)getMail:(NSString*)mail{
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    
    UserVO *user = [SimplePersistance GetUserInfo];
    
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , user.cliente]; 
    request.correo = mail;
    request.solicitud =  [NSNumber numberWithInt:2];
    request.opcionEnvio = @"2";
    
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    request.datos = [[NSMutableDictionary alloc] init];
    
    [hud showInView:self.view];
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        [hud dismiss];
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            [self emailSendOnSuccess:data];
        }
    } errorBlock:^(id error){
        [self emailSendOnError:error];
    }];
}

-(void) showNormalAlert:(NSString*)message selectedType:(NSString*)type setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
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
        alert.lblMessage.text = message;
        [alert titleHidden];
        if ([type isEqualToString:@"1"]) {
            [alert sendDownloadImage];
            [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
            UIFont *font = alert.lblMessage.font;
            alert.lblMessageHeightCheck.constant = 21;
            alert.lblMessageTobtnOk.constant = 20;
            alert.lblTitleTolblMessage.constant = 0;
            alert.lblMessage.font = [font fontWithSize:16];
        } else if ([type isEqualToString:@"2"]) {
            alert.lblTitle.text = @"Comprobante enviado";
            [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
            UIFont *font = alert.lblMessage.font;
            alert.lblMessage.font = [font fontWithSize:12];
        }
        [hud dismiss];
    });
}

-(void) emailSendOnSuccess:(id) data{
    [hud dismiss];
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    [alert restartView];
    alert.newStyle = YES;
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert buttonCancelHidden];
    [alert titleHidden];
    [alert sendDownloadImage];
    alert.lblMessage.text = @"Comprobante enviado";
    [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
    UIFont *font = alert.lblMessage.font;
    alert.lblMessageHeightCheck.constant = 21;
    alert.lblMessageTobtnOk.constant = 20;
    alert.lblTitleTolblMessage.constant = 0;
    alert.lblMessage.font = [font fontWithSize:16];
    
}

-(void) emailSendOnError:(id) data{
    [hud dismiss];
    if ([data isKindOfClass:[NSDictionary class]]) {
            BaseWSResponseVO *responseData = [Parser tryParseData: [[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[BaseWSResponseVO class]];
        }
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert imageHidden];
    [alert buttonCancelHidden];
    [alert setOkButton:nil];
    alert.lblTitle.text = @"Atención";
    alert.lblMessage.text = @"Servicio no disponible en este momento, intente más tarde";
}

#pragma mark Download File
//METODOS PARA DESCARGA DE COMPROBANTE DE GASOLINA

-(void) downloadFileOnSuccess:(id) data{
    NSString *payrollName;
    if([receiptData.menuId isEqualToString:@"1"]){
        // Nomina
        payrollName = @"Nómina";
    }else if([receiptData.menuId isEqualToString:@"2"]){
        // Fondo de Ahorro
        payrollName = @"FondoAhorro";
    }else if([receiptData.menuId isEqualToString:@"3"]){
        // Gasolina
        payrollName = @"Gasolina";
    }else if([receiptData.menuId isEqualToString:@"4"]){
        // PTU
        payrollName = @"PTU";
    }else if([receiptData.menuId isEqualToString:@"5"]){
        // Pension Alimenticia
        payrollName = @"PensiónAlimenticia";
    }else if([receiptData.menuId isEqualToString:@"6"]){
        // Aguinaldo
        payrollName = @"Aguinaldo";
    }
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd_HH_mm_ss"];
    NSDate *currentDay = [[NSDate alloc] init];
    SaveAndShowPDF *open = [[SaveAndShowPDF alloc] init]; // Clase para convertir el string base 64
    docController = [UIDocumentInteractionController interactionControllerWithURL:[NSURL fileURLWithPath:[open showShareFile:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"pdf"] pdfName:[NSString stringWithFormat:@"%@_%@", payrollName, [formatter stringFromDate:currentDay]]]]]; // El metodo de saveAndShow te regresa el string que ocupas.
    docController.delegate = self; // El delegado
    [docController presentOpenInMenuFromRect:self.navigationController.view.frame inView:self.navigationController.view animated:YES]; // Donde tiene que mostrar el share sheet, esto no creo que cambie.
}

-(void)documentInteractionControllerDidDismissOpenInMenu:(UIDocumentInteractionController *)controller{
    //NSLog(@"UIDocumentInteractor LOG");
}

-(void) downloadFileOnError:(id) data{
    [hud dismiss];
    if ([data isKindOfClass:[NSDictionary class]]) {
            BaseWSResponseVO *responseData = [Parser tryParseData: [[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[BaseWSResponseVO class]];
        }
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert imageHidden];
    [alert buttonCancelHidden];
    [alert setOkButton:nil];
    alert.lblTitle.text = @"Atención";
    alert.lblMessage.text = @"Servicio no disponible en este momento, intente más tarde";
}

#pragma mark - IBActions
//ACCIONES DE BOTONES
- (IBAction)sendGasAction:(id)sender {
    AlertWithTextFieldViewControllerViewController *alert = [[AlertWithTextFieldViewControllerViewController alloc] initWithNibName:@"AlertWithTextFieldViewControllerViewController" bundle:[NSBundle mainBundle]];
    
    alert.delegate = self;
    
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert.alertAceptButton setTitle:@"Aceptar" forState:UIControlStateNormal];
    alert.alertTitleLabel.text = @"Enviar";
    alert.alertMessageLabel.text = @"El comprobante se enviará a";
}

- (IBAction)downloadGasAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    
    Colaborador *colaborador = [Colaborador sharedInstance];
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , colaborador.cliente];
    request.correo = [NSString stringWithFormat:@"%@",colaborador.email];
    request.solicitud =  [NSNumber numberWithInt:2];
    request.opcionEnvio = @"1";
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    request.datos = [[NSMutableDictionary alloc] init];
    
    [hud showInView:self.view];
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        [self->hud dismiss];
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
            [self showNormalAlert:@"Comprobante descargado" selectedType:@"1" setAcceptBlock:^{[self downloadFileOnSuccess:data];} andSetCancel:nil];
        }
    } errorBlock:^(id error){
        [self downloadFileOnError:error];
    }];
    
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comprobante de pago gasolina"];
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

-(NSString*)dateString:(NSString*)date onlyMonth:(BOOL)month {
    
    if (month == YES) {
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        dateFormatter.timeStyle = NSDateFormatterFullStyle;
        //Date from String
        [dateFormatter setDateFormat:@"dd-MM-yyyy"];
        NSDate *serviceDate = [dateFormatter dateFromString:date];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        [formatter setDateFormat:@"yyyy"];
        NSString *year = [formatter stringFromDate:serviceDate];
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:serviceDate];
        monthName = [monthName capitalizedString];
        return [NSString stringWithFormat:@"%@ de %@", monthName, year];;
    } else {
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        dateFormatter.timeStyle = NSDateFormatterFullStyle;
        //Date from String
        [dateFormatter setDateFormat:@"yyyy-MM-dd"];
        NSDate *serviceDate = [dateFormatter dateFromString:date];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        [formatter setDateFormat:@"dd"];
        NSString *day = [formatter stringFromDate:serviceDate];
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:serviceDate];
        monthName = [monthName capitalizedString];
        return [NSString stringWithFormat:@"%@ de %@", day, monthName];;
    }
}

@end

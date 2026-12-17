//
//  SimplePayrollDetailViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "SimplePayrollDetailViewController.h"

@interface SimplePayrollDetailViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    UIDocumentInteractionController *docController;
    NSIndexPath *currentIndexPath;
    NSMutableArray *cuentaCorrienteArray;
    NSMutableArray *fondoEmpresaArray;
    NSMutableArray *fondoColaboradorArray;
    NSMutableArray *ahorroadicionalArray;
    NSMutableArray *margenesArray;
    NSMutableArray *autoCopArray;
    NSMutableArray *ahorroadicional2Array;
    NSMutableArray *faerEmpresaArray;
    NSMutableArray *faerColaboradorArray;
    NSMutableArray *mainArray;
    NSMutableArray *datosGasolina;
    NSMutableArray *heightGasolina;
    NSMutableArray *valueTotal;
    NSArray *originalData;
    NSMutableArray *rowSave;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (nonatomic, assign) NSInteger selectCell;
@property (nonatomic, assign) BOOL selectOn;
@property (nonatomic, assign) BOOL cellSelect;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation SimplePayrollDetailViewController

@synthesize payrollData;
@synthesize receiptData;
@synthesize mainTable;
@synthesize backButton;
@synthesize mainTitle;
@synthesize lblTopDate;
@synthesize imgDownIndicator;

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
    // Do any additional setup after loading the view from its nib.
    mainTable.delegate = self;
    mainTable.dataSource = self;
    mainTable.tableFooterView = [[UIView alloc] init];
    cuentaCorrienteArray = [[NSMutableArray alloc] init];
    fondoColaboradorArray = [[NSMutableArray alloc] init];
    fondoEmpresaArray = [[NSMutableArray alloc] init];
    ahorroadicionalArray = [[NSMutableArray alloc] init];
    margenesArray = [[NSMutableArray alloc] init];
    autoCopArray = [[NSMutableArray alloc] init];
    ahorroadicional2Array = [[NSMutableArray alloc] init];
    faerEmpresaArray = [[NSMutableArray alloc] init];
    faerColaboradorArray = [[NSMutableArray alloc] init];
    mainArray = [[NSMutableArray alloc] init];
    valueTotal = [[NSMutableArray alloc] init];
    rowSave = [[NSMutableArray alloc] init];
    
    // SERVICE INVOKE
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    UserVO *user = [SimplePersistance GetUserInfo];
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , user.cliente]; 
    request.correo = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
    request.solicitud =  [NSNumber numberWithInt:2];
    request.opcionEnvio = @"0";
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    request.datos = [[NSMutableDictionary alloc] init];
    
    [hud showInView:self.view];
    
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        [self payrollDetailOnSuccess:data];
    } errorBlock:^(id error){
        [self payrollDetailOnError:error];
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

//CONFIGURACIÓN VISTA DEPENDIENDO DEL DETALLE QEU SE SELECCIONARA

-(void) viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if([receiptData.menuId isEqualToString:@"1"]) {
        // NOMINA
        //[mainTable registerClass:[PayrollReceiptDetailsTableViewCell class] forCellReuseIdentifier:@"nominaPayroll"];
        [mainTable registerNib:[UINib nibWithNibName:@"PayrollReceiptDetailsTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"nominaPayroll"];
        mainTitle.text = @"Nómina";
    }
    else if([receiptData.menuId isEqualToString:@"2"]) {
        // FONDO DE AHORRO
        [mainTable registerNib:[UINib nibWithNibName:@"FondoAhorroDetalleTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"fondoDetallePayroll"];
        mainTitle.text = @"Fondo de ahorro";
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        NSString * language = [[NSLocale preferredLanguages] firstObject];
        [dateFormatter setLocale:[NSLocale localeWithLocaleIdentifier:language]];
        
        dateFormatter.timeStyle = NSDateFormatterFullStyle;
        
        //Date from String
        [dateFormatter setDateFormat:@"dd-MM-yyyy"];
        NSDate *serviceDate = [dateFormatter dateFromString:payrollData.sfechanomina];
        
        // String from Date with format
        [dateFormatter setDateFormat:@"dd MMMM yyyy"];
        NSString *formatedDate = [dateFormatter stringFromDate:serviceDate];
        
        //NSString *formatedDate = dateFormatter string
        lblTopDate.text = [formatedDate capitalizedStringWithLocale:dateFormatter.locale];
        
    }
    else if([receiptData.menuId isEqualToString:@"3"]) {
        // GASOLINA
        [mainTable registerNib:[UINib nibWithNibName:@"GasolinaValeIndividualTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"valeIndividualPayroll"];
        lblTopDate.text = receiptData.sfechanomina;
        [mainTable registerNib:[UINib nibWithNibName:@"GasolinaValeDetalleTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"valeDetallePayroll"];
        mainTitle.text = @"Gasolina";
        imgDownIndicator.hidden = YES;
        datosGasolina = [[NSMutableArray alloc] init];
        heightGasolina = [[NSMutableArray alloc] init];
    }
}

-(void) viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    mainTable.clipsToBounds = YES;
}

#pragma mark - WS Responses
-(void) payrollDetailOnSuccess:(id) data{
    
    [hud dismissAnimated:YES];
    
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
        if([receiptData.menuId isEqualToString:@"1"]){
            // NOMINA - PARSE DATA
            
            PayrollReceiptDetailsTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            
            DatosPensionVO *detail = [Parser tryParseData:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"colaborador"] toObjectOfClass:[DatosPensionVO class]];
            detail.IngresosEgresos = [[NSMutableArray alloc] init];
            NSArray *ingresosEgresos = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"ingresosEgresos"];
            for(int i = 0; i < ingresosEgresos.count; i++){
                [detail.IngresosEgresos addObject:[Parser tryParseData:ingresosEgresos[i] toObjectOfClass:[DatosPensionIngresosEgresosVO class]]];
            }
            
            [cell configureNominaPayrollDetails:detail];
        } else if([receiptData.menuId isEqualToString:@"2"]){
            // FondoTrabajadores Falta
            
            // FONDO DE AHORRO - PARSE DATA
            // data -> response -> movimientos
            // Cuenta Corriente -> "cuentaCorriente"
            // Fondo Empresa -> "fondoEmpresa "
            // Ahorro Adicional -> "ahorroadicional "
            // Margen de Crédito -> "margenes"
            // Autocop -> "autoCop"
            // Ahorro Adicional especial -> "ahorroadicional2 "
            // Fondo Empresa Faer -> "faerEmpresa"
            // Fondo Trabajador Faer -> "faerColaborador "
            NSString *value;
            NSArray *cc = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"cuentaCorriente "];
            [cuentaCorrienteArray addObject:@"CuentaCorriente"];
            if (cc.count > 0) {
                value = [[cc lastObject] objectForKey:@"CuentaCorrienteimp"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < cc.count; i++){
                [cuentaCorrienteArray addObject:[Parser tryParseData:cc[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *fondoE = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"fondoEmpresa "];
            [fondoEmpresaArray addObject:@"FondoEmpresas"];
            if (fondoE.count > 0) {
                value = [[fondoE lastObject] objectForKey:@"fondoEmpimp"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < fondoE.count; i++){
                [fondoEmpresaArray addObject:[Parser tryParseData:fondoE[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *fondoC = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"fondotrabajadores "];
            [fondoColaboradorArray addObject:@"FondoColaborador"];
            if (fondoC.count > 0) {
                value = [[fondoC lastObject] objectForKey:@"fondotrabajado"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < fondoC.count; i++){
                [fondoColaboradorArray addObject:[Parser tryParseData:fondoC[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *ahorroAdicional = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"ahorroadicional "];
            [ahorroadicionalArray addObject:@"AhorroAdicional"];
            if (ahorroAdicional.count > 0) {
                value = [[ahorroAdicional lastObject] objectForKey:@"ahorroadicional"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < ahorroAdicional.count; i++){
                [ahorroadicionalArray addObject:[Parser tryParseData:ahorroAdicional[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *margenes = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"margenes"];
            [margenesArray addObject:@"Margenes"];
            if (margenes.count > 0) {
                [valueTotal addObject:value];
            }
            for(int i = 0; i < margenes.count; i++){
                [margenesArray addObject:[Parser tryParseData:margenes[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *autoCop = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"autoCop "];
            [autoCopArray addObject:@"AutoCop"];
            if (autoCop.count > 0) {
                value = [[autoCop lastObject] objectForKey:@"auntocopimp"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < autoCop.count; i++){
                [autoCopArray addObject:[Parser tryParseData:autoCop[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *ahorroAdicional2 = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"ahorroadicional2 "];
            [ahorroadicional2Array addObject:@"AhorroAdicional2"];
            if (ahorroAdicional2.count > 0) {
                value = [[ahorroAdicional2 lastObject] objectForKey:@"ahorroadicional2"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < ahorroAdicional2.count; i++){
                [ahorroadicional2Array addObject:[Parser tryParseData:ahorroAdicional2[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *faerEmpresa = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"faerEmpresa"];
            [faerEmpresaArray addObject:@"FaerEmpresa"];
            if (faerEmpresa.count > 0) {
                value = [[faerEmpresa lastObject] objectForKey:@"faerdesimpempresa"];
                [valueTotal addObject:value];
            }
            for(int i = 0; i < faerEmpresa.count; i++){
                [faerEmpresaArray addObject:[Parser tryParseData:faerEmpresa[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            NSArray *faerColaborador = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"faerColaborador "];
            [faerColaboradorArray addObject:@"FaerColaborador"];
            if (faerColaborador.count > 0) {
                value = [[faerColaborador lastObject] objectForKey:@"faerdesimpempleado"];
                [valueTotal addObject:value];
            }
            
            originalData = [[NSArray alloc] initWithArray:valueTotal];
            
            for(int i = 0; i < faerColaborador.count; i++){
                [faerColaboradorArray addObject:[Parser tryParseData:faerColaborador[i] toObjectOfClass:[FondoDeAhorroDetalleVO class]]];
            }
            
            if (cc.count > 0) {
                [mainArray addObject:cuentaCorrienteArray];
            }
            
            if (fondoE.count > 0) {
                [mainArray addObject:fondoEmpresaArray];
            }
            
            if (fondoC.count) {
                [mainArray addObject:fondoColaboradorArray];
            }
            
            if (ahorroAdicional.count > 0) {
                [mainArray addObject:ahorroadicionalArray];
            }
            
            if (margenes.count > 0) {
                [mainArray addObject:margenesArray];
            }
            
            if (autoCop.count > 0) {
                [mainArray addObject:autoCopArray];
            }
            
            if (ahorroAdicional2.count > 0) {
                [mainArray addObject:ahorroadicional2Array];
            }
            
            if (faerEmpresa.count > 0) {
                [mainArray addObject:faerEmpresaArray];
            }
            
            if (faerColaborador.count > 0) {
                [mainArray addObject:faerColaboradorArray];
            }
            
            
        } else if([receiptData.menuId isEqualToString:@"3"]){
            // GASOLINA
            
            NSMutableArray *parsedArray = [[NSMutableArray alloc] init];
            NSArray *dataArray = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosgasolina"];
            NSNumber *unidad;
            if(dataArray.count > 0){
                
                for(int i = 0; i < dataArray.count;i++){
                    FechaGasolinaVO *info = [Parser tryParseData:dataArray[i] toObjectOfClass:[FechaGasolinaVO class]];
                    if(i == 0){
                        // First Obj
                        unidad = info.unidad;
                        [heightGasolina addObject:[NSNumber numberWithLong:88]];
                    } else{
                        if(info.unidad != unidad){
                            // DifferentSection
                            [heightGasolina addObject:[NSNumber numberWithLong:88]];
                        } else{
                            // Same Section
                            [heightGasolina addObject:[NSNumber numberWithLong:40]];
                        }
                    }
                    [parsedArray addObject:info];
                }
                datosGasolina = parsedArray;
            } else{
                // NO DATA TO SHOW
            }
        }
        [mainTable reloadData];
    }
}

-(void) payrollDetailOnError:(id) error{
    [hud dismissAnimated:YES];
}

#pragma mark - UITableViewDelegate
//DELEGADOS DE TABLEVIEW

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if([receiptData.menuId isEqualToString:@"3"]){
        return datosGasolina.count;
    } else{
        return mainArray.count;
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Return the number of sections.
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSMutableArray *rows = mainArray[indexPath.row];
    if([receiptData.menuId isEqualToString:@"1"]){
        // NOMINA
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            return (rows.count * 50) + 15 ;
        } else {
            return 50;
        }
    } else if([receiptData.menuId isEqualToString:@"2"]){
         // FONDO DE AHORRO
        if (rowSave.count == 0) {
            return 50;
        } else {
            if ([rowSave containsObject:[NSNumber numberWithInteger:indexPath.row]]) {
                return rows.count * 50;
            } else {
                return 50;
            }
        }
    } else if([receiptData.menuId isEqualToString:@"3"]){
        NSNumber *height = [heightGasolina objectAtIndex:indexPath.row];
        return [height longLongValue];
    } else{
        return 50;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIDentifier = @"";
    if([receiptData.menuId isEqualToString:@"3"]){
        // GASOLINA
        FechaGasolinaVO* gasolinaVale = [datosGasolina objectAtIndex:indexPath.row];
        NSNumber *height = [heightGasolina objectAtIndex:indexPath.row];
        if([height longLongValue] == 88){
            cellIDentifier = @"valeIndividualPayroll";
            GasolinaValeIndividualTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            cell.lblUnityNumber.text = [NSString stringWithFormat:@"%@", gasolinaVale.unidad];
            return cell;
        } else{
            cellIDentifier = @"valeDetallePayroll";
            GasolinaValeDetalleTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            cell.lblValeNumber.text = [NSString stringWithFormat:@"%@", gasolinaVale.valen];
            cell.lblValeDate.text = gasolinaVale.fecha_vale;
            NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
            [formatter setNumberStyle:NSNumberFormatterCurrencyStyle];
            formatter.currencyCode = @"MXN";
            long numberImporte = [gasolinaVale.importe integerValue];
            numberImporte /= 100;
            cell.lblValeAmmount.text = [formatter stringFromNumber:[NSNumber numberWithLong:numberImporte]];
            return cell;
        }
        
    } else{ //if([receiptData.menuId isEqualToString:@"2"]){
        // FONDO DE AHORRO
        cellIDentifier = @"fondoDetallePayroll";
        FondoAhorroDetalleTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[FondoAhorroDetalleTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (rowSave.count > 0) {
            if ([rowSave containsObject:[NSNumber numberWithInteger:indexPath.row]]) {
                [cell.imgExpand setImage:[UIImage imageNamed: @"icnBlackArrowUp"]];
            } else {
                [cell.imgExpand setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
            }
        }
        [cell configureTopData:mainArray[indexPath.row] topValue:originalData[indexPath.row] andSection:(int)indexPath.row title:nil];
        cell.clipsToBounds = YES;
        return cell;
    }
    
}

#pragma mark - WS Call

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if([receiptData.menuId isEqualToString:@"2"]) {
        FondoAhorroDetalleTableViewCell *cell = (FondoAhorroDetalleTableViewCell *)[mainTable cellForRowAtIndexPath: indexPath];
        if (rowSave.count == 0) {
            [cell.imgExpand setImage:[UIImage imageNamed: @"icnBlackArrowUp"]];
            [rowSave addObject:[NSNumber numberWithLong:indexPath.row]];
            [mainTable beginUpdates];
            [mainTable endUpdates];
        } else {
            if ([rowSave containsObject:[NSNumber numberWithInteger:indexPath.row]]) {
                [cell.imgExpand setImage:[UIImage imageNamed: @"icnBlackArrowDown"]];
                [rowSave removeObject:[NSNumber numberWithInteger:indexPath.row]];
                [mainTable beginUpdates];
                [mainTable endUpdates];
            } else {
                [cell.imgExpand setImage:[UIImage imageNamed: @"icnBlackArrowUp"]];
                [rowSave addObject:[NSNumber numberWithLong:indexPath.row]];
                [mainTable beginUpdates];
                [mainTable endUpdates];
            }
        }
    } else {
        _selectOn = !_selectOn;
        NSInteger row = indexPath.row;
        _selectCell = row;
        [mainTable beginUpdates];
        [mainTable endUpdates];
    }
}


- (IBAction)OnBackButton:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark Send Email
//METODOS PARA ENVIAR POR CORREO COMPROBANTE

- (IBAction)OnSendMail:(id)sender {
    AlertWithTextFieldViewControllerViewController *alert = [[AlertWithTextFieldViewControllerViewController alloc] initWithNibName:@"AlertWithTextFieldViewControllerViewController" bundle:[NSBundle mainBundle]];
    
    alert.delegate = self;
    
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert.alertAceptButton setTitle:@"Aceptar" forState:UIControlStateNormal];
    alert.alertTitleLabel.text = @"Enviar";
    alert.alertMessageLabel.text = @"El comprobante se enviará a";
}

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
        BaseWSResponseVO *responseMeta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        
        if([responseMeta.status isEqualToString:@"ERROR"]){
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else{
            [self emailSendOnSuccess:data];
        }
    } errorBlock:^(id error){
        [self emailSendOnError:error];
    }];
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
//METODOS PARA ENVIAR PARA DESCARGAR COMPROBANTE

- (IBAction)OnDownload:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    
    UserVO *user = [SimplePersistance GetUserInfo];
    
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , user.cliente]; 
    request.correo = [NSString stringWithFormat:@"%@",[SimplePersistance GetUserInfo].email];
    request.solicitud =  [NSNumber numberWithInt:2];
    request.opcionEnvio = @"1";
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    request.datos = [[NSMutableDictionary alloc] init];
    
    [hud showInView:self.view];
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        [hud dismiss];
        BaseWSResponseVO *responseMeta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        
        if([responseMeta.status isEqualToString:@"ERROR"]){
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                 if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else{
            [self showNormalAlert:@"Comprobante descargado" selectedType:@"1" setAcceptBlock:^{[self downloadFileOnSuccess:data];} andSetCancel:nil];
        }
    } errorBlock:^(id error){
        [self downloadFileOnError:error];
    }];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comprobante de pago detalle"];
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

-(void) downloadFileOnSuccess:(id) data{
    NSString *payrollName;
    if([receiptData.menuId isEqualToString:@"1"]){
        // Nomina
        payrollName = @"Nómina";
    }
    else if([receiptData.menuId isEqualToString:@"2"]){
        // Fondo de Ahorro
        payrollName = @"FondoAhorro";
    }
    else if([receiptData.menuId isEqualToString:@"3"]){
        // Gasolina
        payrollName = @"Gasolina";
    }
    else if([receiptData.menuId isEqualToString:@"4"]){
        // PTU
        payrollName = @"PTU";
    }
    else if([receiptData.menuId isEqualToString:@"5"]){
        // Pension Alimenticia
        payrollName = @"PensiónAlimenticia";
    }
    else if([receiptData.menuId isEqualToString:@"6"]){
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

@end

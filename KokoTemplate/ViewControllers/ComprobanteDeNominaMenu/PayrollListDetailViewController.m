//
//  PayrollListDetailViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 02/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PayrollListDetailViewController.h"
#import "NominaHeaderTableViewCell.h"
#import "NominaDetailTableViewCell.h"
#import "NominaDetailTotalTableViewCell.h"
#import "PTUDetailTableViewCell.h"
#import "PTUDetailVO.h"
#import "PTUSecondBlockDetail.h"
#import "GasolinaNewViewController.h"

@interface PayrollListDetailViewController (){
    SWRevealViewController *revealController;
    YBHud *hud;
    NSIndexPath *currentIndexPath;
    UserPayrollsVO *selectedPayrollData;
    UIDocumentInteractionController *docController;
    NSMutableArray *dataArrayNew;
    NSArray *originalData;
    DeskChatViewController *action;
    NSIndexPath *currentIndexPathSaving;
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
    NSMutableArray *valueTotal;
    NSArray *originalDataSaving;
    NSMutableArray *rowSave;
    NSMutableArray *dataArrayNewTop;
    NSString *aerEName;
    NSString *aerTName;
}

@property (nonatomic, assign) NSInteger selectCell;
@property (nonatomic, assign) NSInteger arrayIngresosCount;
@property (nonatomic, assign) NSInteger arrayEngresosCount;
@property (nonatomic, assign) BOOL selectOn;
@property (nonatomic, assign) BOOL selectFirst;
@property (nonatomic, assign) BOOL selectSecond;
@property (nonatomic, assign) BOOL selectFirstRow;
@property (nonatomic, assign) BOOL selectSecondtRow;
@property (nonatomic, assign) BOOL switchOn;
@property (nonatomic, assign) BOOL headerIngresos;
@property (nonatomic, assign) BOOL fondoDetailOn;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (nonatomic, assign) int count;

@end

@implementation PayrollListDetailViewController
@synthesize beneficiarioData;
@synthesize mainTable;
@synthesize dataArray;
@synthesize receiptData;
@synthesize mainTitle;

- (void)viewDidLoad {
    [super viewDidLoad];
    action = [[DeskChatViewController alloc]init];
    // Loader view
    dataArrayNew = [[NSMutableArray alloc] init];
    currentIndexPath = nil;
    mainTable.tableFooterView = [[UIView alloc] init];
    mainTable.delegate = self;
    mainTable.dataSource = self;
    if([receiptData.menuId isEqualToString:@"2"]) {
        _count = 0;
        currentIndexPathSaving = nil;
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
        dataArrayNewTop = [[NSMutableArray alloc] init];
        aerEName = nil;
        aerTName = nil;
    }
}

-(void) configureTableWithReceiptData:(UserPayrollsVO*) userData{
    receiptData = userData;
}

//SE VALIDA QUE TIPO DE COMRPBANTE SE ACCEDIO Y SE CONFIGURA LA VISTA.

-(void)setData {
    if([receiptData.menuId isEqualToString:@"1"]){
        // NOMINA
        //[mainTable registerClass:[PayrollReceiptDetailsTableViewCell class] forCellReuseIdentifier:@"nominaPayroll"];
        [mainTable registerNib:[UINib nibWithNibName:@"PayrollReceiptDetailsTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"nominaPayroll"];
        [mainTable registerNib:[UINib nibWithNibName:@"NominaHeaderTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"nominaHeaderPayrollCell"];
        [mainTable registerNib:[UINib nibWithNibName:@"NominaDetailTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"nominaDetailPayrollCell"];
        [mainTable registerNib:[UINib nibWithNibName:@"NominaDetailTotalTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"nominaTotalPayrollCell"];
        mainTitle.text = @"Nómina";
    } else if([receiptData.menuId isEqualToString:@"2"]){
        // FONDO DE AHORRO
        [mainTable registerNib:[UINib nibWithNibName:@"FondoAhorroDetalleTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"fondoDetallePayroll"];
        [mainTable registerNib:[UINib nibWithNibName:@"FondoAhorroPayrollTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"fondoPayroll"];
        mainTitle.text = @"Fondo de ahorro";
    } else if([receiptData.menuId isEqualToString:@"3"]){
        // GASOLINA
        [mainTable registerNib:[UINib nibWithNibName:@"GasolinaPayrollTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"gasolinaPayroll"];
        mainTitle.text = @"Gasolina";
    } else if([receiptData.menuId isEqualToString:@"4"]){
        // PTU
        [mainTable registerNib:[UINib nibWithNibName:@"PTUDetailTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"ptuDetailCell"];
        mainTitle.text = @"PTU";
    }else if([receiptData.menuId isEqualToString:@"5"]){
        // PENSION ALIMENTICIA
        [mainTable registerNib:[UINib nibWithNibName:@"PensionAlimenticiaTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"pensionPayroll"];
        mainTitle.text = @"Pensión alimenticia";
    }else{
        // AGUINALDO
        [mainTable registerNib:[UINib nibWithNibName:@"AguinaltoPayrollTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"aguinaldoPayroll"];
        mainTitle.text = @"Aguinaldo";
    }
    
    if(dataArray.count > 0){
        [mainTable reloadData];
        originalData = [[NSArray alloc] initWithArray:dataArray];
        dataArrayNew = dataArray;
    }
}

-(void) viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self setData];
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

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - UITableViewDelegate
//DELEGADOS DE TABLEVIEW

-(void) viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    mainTable.clipsToBounds = YES;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (_switchOn == YES) {
        return dataArrayNew.count;
    } else {
        return dataArray.count;
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Return the number of sections.
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if([receiptData.menuId isEqualToString:@"1"]){
        // NOMINA
        //        if ([indexPath row] == _selectCell && _selectOn == YES) {
        if (_switchOn == YES) {
            if ([dataArrayNew[indexPath.row] isKindOfClass:[UserPayrollsVO class]]) {
                return 50;
            } else if (indexPath.row == currentIndexPath.row + 1 || indexPath.row == currentIndexPath.row + 2 + _arrayIngresosCount){
                return 40;
            } else if (indexPath.row == currentIndexPath.row +3+ (_arrayIngresosCount + _arrayEngresosCount)) {
                return 90;
            } else {
                if (_selectFirst == YES && _selectSecond == YES) {
                    return 0;
                }
                
                if (_selectFirst) {
                    if (indexPath.row > currentIndexPath.row + 1 && indexPath.row < currentIndexPath.row + 2 + _arrayIngresosCount ) {
                        return 0;
                    }
                } else if (_selectSecond) {
                    if (indexPath.row > currentIndexPath.row +1 + _arrayIngresosCount && indexPath.row < currentIndexPath.row +3+ (_arrayIngresosCount + _arrayEngresosCount)) {
                        return 0;
                    }
                } else {
                    return 32;
                }
            };
            
        }
    } else if([receiptData.menuId isEqualToString:@"2"]){
        // FONDO DE AHORRO
        if (_switchOn == YES) {
            if (rowSave.count == 0) {
                return 50;
            } else {
                // Verificamos que el elemento sea un NSArray antes de acceder a .count.
                // dataArrayNew puede contener objetos VO planos (no arrays anidados) dependiendo
                // del tipo de respuesta del servidor — sin este guard crashea con NSInvalidArgumentException.
                id element = dataArrayNew[indexPath.row];
                if ([element isKindOfClass:[NSArray class]] &&
                    [rowSave containsObject:[NSNumber numberWithInteger:indexPath.row]]) {
                    NSArray *rows = (NSArray *)element;
                    return rows.count * 50;
                } else {
                    return 50;
                }
            }
        } else {
            return 50;
        }
    } else if([receiptData.menuId isEqualToString:@"3"]){
        // GASOLINA
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            GasolinaPayrollTableViewCell * cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            return [cell getHeightForThisRow];
        } else {
            return 50;
        }
    } else if([receiptData.menuId isEqualToString:@"4"]){
        // PTU
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            return 387;
        } else {
            return 50;
        }
    } else if([receiptData.menuId isEqualToString:@"5"]){
        // PENSION ALIMENTICIA
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            return 230;
        } else {
            return 50;
        }
    } else if([receiptData.menuId isEqualToString:@"6"]){
        // AGUINALDO
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            return 230;
        } else {
            return 50;
        }
    }
    return 50;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIDentifier = @"";
    if([receiptData.menuId isEqualToString:@"1"]){
        UserPayrollsVO *data = dataArray[indexPath.row];
        // NOMINA
        if (_switchOn == YES) {
            UserPayrollsVO *dataNew = dataArrayNew[indexPath.row];
            if ([dataArrayNew[indexPath.row] isKindOfClass:[UserPayrollsVO class]]) {
                cellIDentifier = @"nominaPayroll";
                PayrollReceiptDetailsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
                [cell configureCellWithData:dataNew];
                [cell setParentView:self];
                cell.clipsToBounds = YES;
                return cell;
            } else {
                if (indexPath.row == currentIndexPath.row + 1 || indexPath.row == currentIndexPath.row +2 + _arrayIngresosCount) {
                    NominaHeaderTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"nominaHeaderPayrollCell"];
                    if(!cell) {
                        cell = [[NominaHeaderTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"nominaHeaderPayrollCell"];
                    }
                    
                    DatosPensionVO *ingresoEgreso = dataArrayNew[indexPath.row];
                    NSString *ammount;
                    if (indexPath.row == currentIndexPath.row + 1) {
                        cell.lblDescription.text = @"Ingresos";
                        ammount = [NSString stringWithFormat:@"%@", ingresoEgreso.mtotalingresos];
                        cell.lblAmount.text = ammount;
                    } else {
                        cell.lblDescription.text = @"Deducciones";
                        ammount = [NSString stringWithFormat:@"%@", ingresoEgreso.mtotalegresos];
                        cell.lblAmount.text = ammount;
                    }
                    cell.selectionStyle = UITableViewCellSelectionStyleNone;
                    [cell setUserInteractionEnabled:YES];
                    cell.clipsToBounds = YES;
                    return cell;
                } else if (indexPath.row == currentIndexPath.row +3+ (_arrayIngresosCount + _arrayEngresosCount)){
                    NominaDetailTotalTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"nominaTotalPayrollCell"];
                    if(!cell) {
                        cell = [[NominaDetailTotalTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"nominaTotalPayrollCell"];
                    }
                    cell.totalLabel.text = dataArrayNew[indexPath.row];
                    cell.selectionStyle = UITableViewCellSelectionStyleNone;
                    [cell setUserInteractionEnabled:NO];
                    cell.clipsToBounds = YES;
                    return cell;
                    return nil;
                } else {
                    NominaDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"nominaDetailPayrollCell"];
                    if(!cell) {
                        cell = [[NominaDetailTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"nominaDetailPayrollCell"];
                    }
                    DatosPensionIngresosEgresosVO *ingresoEgreso = dataArrayNew[indexPath.row];
                    cell.lblDescription.text = ingresoEgreso.cdescripcionmovimiento;
                    cell.lblAmmount.text = ingresoEgreso.mimporte;
                    cell.selectionStyle = UITableViewCellSelectionStyleNone;
                    [cell setUserInteractionEnabled:NO];
                    cell.clipsToBounds = YES;
                    return cell;
                }
            }
        } else {
            cellIDentifier = @"nominaPayroll";
            PayrollReceiptDetailsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            [cell configureCellWithData:data];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.clipsToBounds = YES;
            [cell setParentView:self];
            return cell;
        }
    } else if([receiptData.menuId isEqualToString:@"2"]){
        // FONDO DE AHORRO
        UserPayrollsVO *data = dataArray[indexPath.row];
        if (_switchOn == YES) {
            UserPayrollsVO *dataNew = dataArrayNew[indexPath.row];
            if ([dataArrayNew[indexPath.row] isKindOfClass:[UserPayrollsVO class]]) {
                cellIDentifier = @"fondoPayroll";
                FondoAhorroPayrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                [cell configureCellWithData:dataNew];
                [cell setParentView:self];
                return cell;
            } else {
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
                NSString *overrideTitle = nil;
                if ([dataArrayNew[indexPath.row][0] isEqualToString: @"FaerColaborador"]) {
                    overrideTitle = aerTName ?: nil;
                } else if ([dataArrayNew[indexPath.row][0]  isEqualToString: @"FaerEmpresa"]) {
                    overrideTitle = aerEName ?: nil;
                }
                [cell configureTopData:dataArrayNew[indexPath.row] topValue:dataArrayNewTop[indexPath.row] andSection:(int)indexPath.row title:overrideTitle];
                cell.clipsToBounds = YES;
//                _count = _count+1;
                return cell;
            }
        } else {
            cellIDentifier = @"fondoPayroll";
            FondoAhorroPayrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            [cell configureCellWithData:data];
            [cell setParentView:self];
            return cell;
        }
    } else if([receiptData.menuId isEqualToString:@"3"]){
        // GASOLINA
        cellIDentifier = @"gasolinaPayroll";
        GasolinaPayrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        UserPayrollsVO *data = dataArray[indexPath.row];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell configureWithData:data];
        [cell setParentView:self andIndex:indexPath];
        return cell;
    } else if([receiptData.menuId isEqualToString:@"4"]){
        // PTU
        cellIDentifier = @"ptuDetailCell";
        PTUDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        UserPayrollsVO *data = dataArray[indexPath.row];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell configureWithData: data];
        [cell setParentView:self];
        return cell;
    } else if([receiptData.menuId isEqualToString:@"5"]){
        // PENSION ALIMENTICIA
        cellIDentifier = @"pensionPayroll";
        PensionAlimenticiaTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        UserPayrollsVO *data = dataArray[indexPath.row];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell configureWithData:data];
        [cell setParentView:self];
        return cell;
    } else{
        // AGUINALDO
        cellIDentifier = @"aguinaldoPayroll";
        AguinaltoPayrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        UserPayrollsVO *data = dataArray[indexPath.row];
        [cell configureWithData: data];
        [cell setParentView:self];
        return cell;
    }
}

#pragma mark - OnDownLoadFile
//DESCARGA DE ARCHIVO

-(void) OnDownloadFileWithData:(UserPayrollsVO *) cPayrollData{
    selectedPayrollData = cPayrollData;
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Descargando"];
    
    UserVO *user = [SimplePersistance GetUserInfo];
    
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    UserPayrollsVO *payrollData = selectedPayrollData;
    request.tipo_Constancia = [NSNumber numberWithLong:[receiptData.menuId integerValue]];
    request.num_empleado = [NSString stringWithFormat: @"%d" , user.cliente]; 
    request.correo = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email ];
    request.solicitud =  [NSNumber numberWithInt:2];
    request.opcionEnvio = @"1";
    // Date Re-order
    NSArray *terms = [payrollData.sfechanomina componentsSeparatedByString:@"-"];
    NSArray* reversedArray = [[terms reverseObjectEnumerator] allObjects];
    request.fecha = [NSString stringWithFormat:@"%@-%@-%@", reversedArray[0], reversedArray[1], reversedArray[2]];
    request.datos = [[NSMutableDictionary alloc] init];
    if([receiptData.menuId isEqualToString:@"5"]){
    
        request.datos = [beneficiarioData mutableCopy];
        NSNumber *number =  [NSNumber numberWithInteger:[[beneficiarioData objectForKey:@"num_beneficiario"] intValue]];
        [request.datos setObject:number forKey:@"num_beneficiario"];
    }
    [hud showInView:self.view];
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        BaseWSResponseVO *responseMeta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseMeta.status isEqualToString:@"ERROR"]){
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
        } else{
            [self showNormalAlert:@"Comprobante descargado" selectedType:@"1" setAcceptBlock:^{[self downloadFileOnSuccess:data];} andSetCancel:nil];
        }
    } errorBlock:^(id error){
        [self downloadFileOnError:error];
    }];
}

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

-(void) downloadFileOnError:(id) data{
    [hud dismiss];
    [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
}

#pragma mark - Alert With Text

-(void) openAlertWithTextField:(UserPayrollsVO *) cPayrollData{
    
    selectedPayrollData = cPayrollData;
    AlertWithTextFieldViewControllerViewController *alert = [[AlertWithTextFieldViewControllerViewController alloc] initWithNibName:@"AlertWithTextFieldViewControllerViewController" bundle:[NSBundle mainBundle]];
    
    alert.delegate = self;
    
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert.alertAceptButton setTitle:@"Aceptar" forState:UIControlStateNormal];
    alert.alertTitleLabel.text = @"Enviar";
    alert.alertMessageLabel.text = @"El comprobante se enviará a";
}

//METODOS PARA ENVIAR COMPROBANTE POR CORREO

-(void)getMail:(NSString*)mail{
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    
    UserVO *user = [SimplePersistance GetUserInfo];
    
    UserPayrollRequest *request = [[UserPayrollRequest alloc] init];
    // Details WS Calls
    UserPayrollsVO *payrollData = selectedPayrollData;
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
    if([receiptData.menuId isEqualToString:@"5"]){
        request.datos = [beneficiarioData mutableCopy];
    }
    [hud showInView:self.view];
    [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
        BaseWSResponseVO *responseMeta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseMeta.status isEqualToString:@"ERROR"]){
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

#pragma mark - WS Call

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_switchOn == YES && [receiptData.menuId isEqualToString:@"1"]) {
        
        if (indexPath.row == currentIndexPath.row) {
            _switchOn = NO;
            [dataArray removeAllObjects];
            [dataArrayNew removeAllObjects];
            [dataArray addObjectsFromArray:originalData];
//            [dataArrayNew addObjectsFromArray:originalData];
            [mainTable reloadData];
        } else if (indexPath.row == currentIndexPath.row + 1) {
            if  (_selectFirst == NO) {
                _selectFirst = YES;
            } else {
                _selectFirst = NO;
            }
            
            if (_selectSecond == YES) {
                _selectSecond = YES;
            } else {
                _selectSecond = NO;
            }
            
            [mainTable beginUpdates];
            
            [mainTable endUpdates];
        } else if (indexPath.row == currentIndexPath.row + 2 + _arrayIngresosCount) {
            if  (_selectSecond == NO) {
                _selectSecond = YES;
            } else {
                _selectSecond = NO;
            }
            
            if (_selectFirst == YES) {
                _selectFirst = YES;
            } else {
                _selectFirst = NO;
            }
            
            [mainTable beginUpdates];
            
            [mainTable endUpdates];
        } else {
            _switchOn = NO;
            _selectFirst = YES;
            _selectSecond = YES;
            hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
            [dataArray removeAllObjects];
            [dataArrayNew removeAllObjects];
            [dataArray addObjectsFromArray:originalData];
//            [dataArrayNew addObjectsFromArray:originalData];
            [mainTable reloadData];
            NSInteger egresosInteger = _arrayEngresosCount;
            int egresosInt = (int) egresosInteger;
            NSInteger ingresosInteger = _arrayIngresosCount;
            int ingresosInt = (int) ingresosInteger;
            NSInteger indexCurrent = indexPath.row;
            int indexNumber = (int) indexCurrent;
            int indexRow = indexNumber  - egresosInt - ingresosInt - 3;
            if (indexRow >= 0) {
            } else {
                indexRow = indexRow * -1;
            }
            NSIndexPath *newIndexPath = [NSIndexPath indexPathForRow:indexRow inSection:indexPath.section];
            UserPayrollsVO *payrollData;
            int current = (int)currentIndexPath.row;
            int checkFinalIndex = current+3+ egresosInt + ingresosInt;
            if (indexNumber > checkFinalIndex) {
                currentIndexPath = newIndexPath;
                payrollData = dataArray[indexRow];
            } else {
                currentIndexPath = indexPath;
                payrollData = dataArray[indexPath.row];
            }
            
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
            if([receiptData.menuId isEqualToString:@"5"]){
                request.datos = [beneficiarioData mutableCopy];
            }
            [hud showInView:self.view];
            
            [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
                [self payrollDetailOnSuccess:data];
            } errorBlock:^(id error){
                [self payrollDetailOnError:error];
            }];
        }
    } else if([receiptData.menuId isEqualToString:@"2"]) {
        // Fondo de ahorro
        if (_switchOn == YES) {
            if (indexPath.row == currentIndexPath.row) {
                _switchOn = NO;
                _fondoDetailOn = NO;
                _count = 0;
                [dataArray removeAllObjects];
                [dataArrayNew removeAllObjects];
                [dataArrayNewTop removeAllObjects];
                [dataArray addObjectsFromArray:originalData];
                [mainArray removeAllObjects];
                currentIndexPath = indexPath;
                //            [dataArrayNew addObjectsFromArray:originalData];
                [mainTable reloadData];
            } else {
                if ([dataArrayNew[indexPath.row] isKindOfClass:[UserPayrollsVO class]]) {
                    [dataArray removeAllObjects];
                    [dataArrayNew removeAllObjects];
                    [dataArrayNewTop removeAllObjects];
                    [dataArray addObjectsFromArray:originalData];
                    _fondoDetailOn = YES;
                    _switchOn = YES;
                    _count = 0;
                    int pressIndex = (int)indexPath.row - (int)mainArray.count;
                    if (pressIndex >= 0) {
                    } else {
                        pressIndex = pressIndex * -1;
                    }
                    int indexRow = pressIndex + (int)currentIndexPath.row;
                    [mainArray removeAllObjects];
                    if ((int)indexPath.row > indexRow) {
                        currentIndexPath = [NSIndexPath indexPathForRow:indexRow inSection:indexPath.section];
                        [self fondoServices:indexRow];
                    } else {
                        currentIndexPath = indexPath;
                        [self fondoServices:(int)indexPath.row];
                    }
                } else {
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
                }
            }
            
        } else {
            _fondoDetailOn = YES;
            _switchOn = YES;
            currentIndexPath = indexPath;
            [self fondoServices:(int)indexPath.row];
            
//            SimplePayrollDetailViewController *detail = [[SimplePayrollDetailViewController alloc] initWithNibName:@"SimplePayrollDetailViewController" bundle:[NSBundle mainBundle]];
//            detail.receiptData = receiptData;
//            detail.payrollData = dataArray[indexPath.row];
            
//            [self.navigationController pushViewController:detail animated:YES];
        }
    } else if([receiptData.menuId isEqualToString:@"3"]) {
        //Gasolina Detail
        GasolinaNewViewController *gasNew = [[GasolinaNewViewController alloc]initWithNibName:@"GasolinaNewViewController" bundle:[NSBundle mainBundle]];
        gasNew.receiptData = receiptData;
        UserPayrollsVO *data = dataArray[indexPath.row];
        gasNew.payrollData = data;
        [self.navigationController pushViewController:gasNew animated:YES];
    } else {
        
        if ([indexPath row] == _selectCell && _selectOn == YES) {
            _selectOn = NO;
            [mainTable beginUpdates];
            [mainTable endUpdates];
        } else {
            hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
            if([receiptData.menuId isEqualToString:@"1"]) {
                _selectFirst = YES;
                _selectSecond = YES;
            }
            currentIndexPath = indexPath;
            UserVO *user = [SimplePersistance GetUserInfo];
            UserPayrollsVO *payrollData = dataArray[indexPath.row];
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
            if([receiptData.menuId isEqualToString:@"5"]){
                request.datos = [beneficiarioData mutableCopy];
            }
            [hud showInView:self.view];
            
            [PayrollsWSFacade nominaDetailForDate:request successBlock:^(id data){
                [self payrollDetailOnSuccess:data];
            } errorBlock:^(id error){
                [self payrollDetailOnError:error];
            }];
        }
    }
}

#pragma mark - Gasolina public functions

-(void) GasolinaOnValeDetail:(UserPayrollsVO*) data{
    SimplePayrollDetailViewController *detail = [[SimplePayrollDetailViewController alloc] initWithNibName:@"SimplePayrollDetailViewController" bundle:[NSBundle mainBundle]];
    detail.receiptData = receiptData;
    detail.payrollData = data;
    [self.navigationController pushViewController:detail animated:YES];
}

#pragma marl - FONDO Services

-(void) fondoServices:(int)index {
    // SERVICE INVOKE
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        UserVO *user = [SimplePersistance GetUserInfo];
        UserPayrollsVO *payrollData = dataArray[index];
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
    } else{
        if([receiptData.menuId isEqualToString:@"1"]){
            // NOMINA
            
            PayrollReceiptDetailsTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            
            if(!cell){
                cell = [[PayrollReceiptDetailsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"nominaPayroll"];
            }
            
            DatosPensionVO *detail = [Parser tryParseData:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"colaborador"] toObjectOfClass:[DatosPensionVO class]];
            detail.IngresosEgresos = [[NSMutableArray alloc] init];
            NSArray *ingresosEgresos = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"ingresosEgresos"];
            for(int i = 0; i < ingresosEgresos.count; i++){
                [detail.IngresosEgresos addObject:[Parser tryParseData:ingresosEgresos[i] toObjectOfClass:[DatosPensionIngresosEgresosVO class]]];
            }
            NSMutableArray *arrayIngresos = [cell getArrayDataIngreso:detail];
            NSMutableArray *arrayEgresos = [cell getArrayDataEngreso:detail];
            _arrayIngresosCount =  arrayIngresos.count;
            _arrayEngresosCount = arrayEgresos.count;
            
            [dataArrayNew insertObject:detail atIndex:currentIndexPath.row + 1];
            
            for(int i = 0; i < arrayIngresos.count; i++){
                [dataArrayNew insertObject:arrayIngresos[i] atIndex:currentIndexPath.row + 2 + i];
            }
            
            [dataArrayNew insertObject:detail atIndex:currentIndexPath.row + 2 + (arrayIngresos.count)];
            
            for(int i = 0; i < arrayEgresos.count; i++){
                [dataArrayNew insertObject:arrayEgresos[i] atIndex:currentIndexPath.row +3 + (arrayIngresos.count +i)];
            }
            
            NSString *total = [cell totalAmount:detail];
            [arrayIngresos removeAllObjects];
            [arrayEgresos removeAllObjects];
            int original = (int) originalData.count;
            [dataArrayNew insertObject:total atIndex:currentIndexPath.row +3+ (_arrayIngresosCount + _arrayEngresosCount)];
            
            _switchOn = YES;
            
            [mainTable reloadData];
        } else if([receiptData.menuId isEqualToString:@"2"]){
            // FONDO DE AHORRO
            if (_fondoDetailOn != YES) {
                FondoAhorroPayrollTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            } else {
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
                [cuentaCorrienteArray removeAllObjects];
                [fondoEmpresaArray removeAllObjects];
                [fondoColaboradorArray removeAllObjects];
                [ahorroadicionalArray removeAllObjects];
                [margenesArray removeAllObjects];
                [autoCopArray removeAllObjects];
                [ahorroadicional2Array removeAllObjects];
                [faerEmpresaArray removeAllObjects];
                [faerColaboradorArray removeAllObjects];
                [mainArray removeAllObjects];
                
                [valueTotal removeAllObjects];
                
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
                
                NSString *aerENameValue = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"aerEName"];
                aerEName = aerENameValue;
                NSString *aerTNameValue = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"movimientos"] objectForKey:@"aerTName"];
                aerTName = aerTNameValue;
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
                
                originalDataSaving = [[NSArray alloc] initWithArray:valueTotal];
                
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
                
                NSArray *topArray = originalData;
                
                for(int i = 0; i < mainArray.count; i++) {
                    NSArray *reversed = [[mainArray reverseObjectEnumerator] allObjects];
                    [dataArrayNew insertObject:reversed[i] atIndex:currentIndexPath.row + 1];
                }
                
                [dataArrayNewTop addObjectsFromArray:topArray];
                for(int i = 0; i < originalDataSaving.count; i++) {
                    NSArray *reversedTop = [[originalDataSaving reverseObjectEnumerator] allObjects];
                    [dataArrayNewTop insertObject:reversedTop[i] atIndex:currentIndexPath.row + 1];
                }
                
                [mainTable reloadData];
            }
            
        } else if([receiptData.menuId isEqualToString:@"3"]){
            // GASOLINA
            GasolinaPayrollTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            NSMutableArray *parsedArray = [[NSMutableArray alloc] init];
            NSArray *dataArray = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosgasolina"];
            if(dataArray.count > 0){
                for(int i = 0; i < dataArray.count;i++){
                    FechaGasolinaVO *info = [Parser tryParseData:dataArray[i] toObjectOfClass:[FechaGasolinaVO class]];
                    [parsedArray addObject:info];
                }
                [cell configureDetail:parsedArray];
            } else{
                // NO DATA TO SHOW
            }
            
        } else if([receiptData.menuId isEqualToString:@"4"]){
            // PTU
            PTUDetailTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            PTUDetailVO *totalData = [Parser tryParseData:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosutilidades"] toObjectOfClass:[PTUDetailVO class]];
            [cell configurePTUTotal:totalData];
            NSArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosutilidades2"];
            [cell configurePTUSecondBlock:result];
        } else if([receiptData.menuId isEqualToString:@"5"]){
            // PENSION ALIMENTICIA
            PensionAlimenticiaTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            
            FechasPensionesVO *datosPension = [Parser tryParseData: [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosPension"] toObjectOfClass:[FechasPensionesVO class]];
            
            [cell configureDetail:datosPension];
            
        } else{
            //AGUINALDO
            AguinaltoPayrollTableViewCell *cell = [mainTable cellForRowAtIndexPath:currentIndexPath];
            FechasAguinaldoVO *datosAguinaldo = [Parser tryParseData:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosaguinaldo2"][0] toObjectOfClass:[FechasAguinaldoVO class]];
            NSArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosaguinaldo"];
            datosAguinaldo.totalapagar2 = [result valueForKey:@"totalapagar2"];
            [cell configureAguinaldoDetail:datosAguinaldo];
            FechasAguinaldoVO *datosAguinaldo2 = [Parser tryParseData:[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosaguinaldo2"][1] toObjectOfClass:[FechasAguinaldoVO class]];
            [cell configureISRDetail:datosAguinaldo2];
        }
        
        if (_switchOn == YES) {
            
        } else {
            _selectOn = !_selectOn;
            NSInteger row = [currentIndexPath row];
            _selectCell = row;
            [mainTable beginUpdates];
            [mainTable endUpdates];
        }
    }
  
}

-(void) payrollDetailOnError:(id) error{
    [hud dismissAnimated:YES];
}

#pragma mark - Navigation Methods

- (IBAction)OnBack:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comprobante de pago lista"];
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

@end

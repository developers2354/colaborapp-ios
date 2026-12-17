//
//  AdditionalDaysModalViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/17/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AdditionalDaysModalViewController.h"
#import "ManagerHolidaysWS.h"
#import "AdditionalDaysVO.h"

#import "EmploymentLettersIconTableViewCell.h"
#define CELL_LIST_ID @"IconCell"

@interface AdditionalDaysModalViewController () {
    NSMutableArray*listItems;
    YBHud *hud;
    NSMutableArray *optionArray;
    NSIndexPath *currentIndexPath;
    NSLayoutConstraint *_textViewHeightConstraint;
    int _addedDays;   // días capturados con éxito; el padre espera a que Oracle refleje el nuevo saldo
}

@property (weak, nonatomic) IBOutlet UIView *addView;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *lastCaptureLabel;
@property (weak, nonatomic) IBOutlet UILabel *lastCaptureDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *addLabel;
@property (weak, nonatomic) IBOutlet UILabel *addDaysLabel;
@property (weak, nonatomic) IBOutlet UIButton *minusButton;
@property (weak, nonatomic) IBOutlet UIButton *plusButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewTopConstraint;
@property (weak, nonatomic) IBOutlet UIView *motiveView;
@property (weak, nonatomic) IBOutlet UITableView *selectTableView;
@property (weak, nonatomic) IBOutlet UITextView *reasonTextView;
@property (weak, nonatomic) IBOutlet UIButton *reasonCancelButton;
@property (weak, nonatomic) IBOutlet UIButton *reasonAcceptButton;

@property (strong, nonatomic) NSString *optionName;
@property (nonatomic, assign) int dayCount;
@property (nonatomic, assign) int idu_motivo;
@property (nonatomic, assign) int generalCount;

@end

@implementation AdditionalDaysModalViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    listItems = [[NSMutableArray alloc] init];
    optionArray = [[NSMutableArray alloc] init];
    _selectTableView.delegate = self;
    _selectTableView.dataSource = self;
    _selectTableView.tableFooterView = [[UIView alloc] init];
    _selectTableView.scrollEnabled = YES;
    _selectTableView.userInteractionEnabled = YES;
    [_reasonTextView setUserInteractionEnabled:NO];
    [_nextButton setUserInteractionEnabled:NO];
    if (IS_IPHONE_5) {
        UIFont *font = _titleLabel.font;
        _titleLabel.font = [font fontWithSize:18];
        UIFont *fontText = _lastCaptureLabel.font;
        _lastCaptureLabel.font = [fontText fontWithSize:12];
        _addLabel.font = [fontText fontWithSize:12];
    }
    [self connected];
    _dayCount = 0;
    _idu_motivo = 0;
    _generalCount = 0;
    _addDaysLabel.text = [NSString stringWithFormat:@"%.f", _workerDates.num_adicionales];
    int lastCaptureServiceDays = [[NSNumber numberWithFloat:_workerDates.num_adicionales] intValue];
    _lastCaptureDaysLabel.text = [NSString stringWithFormat:@"%d", lastCaptureServiceDays];
    [_reasonAcceptButton setUserInteractionEnabled:NO];
    _reasonTextView.delegate = self;
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    [self registerForKeyboardNotifications];
    _reasonTextView.text = @"";

    // Collapse the comment textView initially — only expand when "Otro" is selected
    for (NSLayoutConstraint *c in _reasonTextView.constraints) {
        if (c.firstAttribute == NSLayoutAttributeHeight) {
            _textViewHeightConstraint = c;
            break;
        }
    }
    _textViewHeightConstraint.constant = 0;
    _reasonTextView.hidden = YES;

    // Expand motiveView to use 78% of screen height so the list shows more items
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    CGFloat motiveViewHeight = screenHeight * 0.78;
    _viewTopConstraint.constant = (screenHeight - motiveViewHeight) / 2.0;
    for (NSLayoutConstraint *c in _motiveView.constraints) {
        if (c.firstAttribute == NSLayoutAttributeHeight) {
            c.constant = motiveViewHeight;
            break;
        }
    }
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _addView.layer.cornerRadius = 5;
    _addDaysLabel.layer.cornerRadius = 5;
    _addDaysLabel.clipsToBounds = YES;
    _cancelButton.layer.cornerRadius = _cancelButton.frame.size.height / 2.0;
    _cancelButton.clipsToBounds = YES;
    _nextButton.layer.cornerRadius = _nextButton.frame.size.height / 2.0;
    _nextButton.clipsToBounds = YES;
    _reasonTextView.layer.cornerRadius = 5;
    _motiveView.layer.cornerRadius = 5;
    _reasonAcceptButton.layer.cornerRadius = _reasonAcceptButton.frame.size.height / 2.0;
    _reasonAcceptButton.clipsToBounds = YES;
    _reasonCancelButton.layer.cornerRadius = _reasonCancelButton.frame.size.height / 2.0;
    _reasonCancelButton.clipsToBounds = YES;
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)minusAction:(id)sender {
    if (_dayCount == 0 && _generalCount == 0) {
        [_nextButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        [_nextButton setUserInteractionEnabled:NO];
    } else {
        [_nextButton setUserInteractionEnabled:YES];
        [_nextButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        int newCount = [_addDaysLabel.text intValue] - 1;
        _dayCount = _dayCount*-1;
        if (_generalCount == _dayCount) {
            [_minusButton setTitleColor:[UIColor colorNamed:@"Vacaciones_Text_Soft"] forState:UIControlStateNormal];
        } else if ((newCount <= 98) &&  _generalCount == _dayCount) {
            [_plusButton setTitleColor:[UIColor colorNamed:@"Labels_primary_blue_white"] forState:UIControlStateNormal];
        } else {
            
            [_minusButton setTitleColor:[UIColor colorNamed:@"Labels_primary_blue_white"] forState:UIControlStateNormal];
            _generalCount = _generalCount -1;
            _addDaysLabel.text = [NSString stringWithFormat:@"%d", newCount];
            if ((_generalCount == 0 && _dayCount == 0) || newCount == [_lastCaptureDaysLabel.text intValue]) {
                [_nextButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
                [_nextButton setUserInteractionEnabled:NO];
                [_minusButton setTitleColor:[UIColor colorNamed:@"Vacaciones_Text_Soft"] forState:UIControlStateNormal];
            }
        }
        _dayCount = _dayCount*-1;
    }
}

- (IBAction)plusAction:(id)sender {
    [_nextButton setUserInteractionEnabled:YES];
    [_nextButton setBackgroundColor:[UIColor  colorNamed:@"Primary"]];
    if ([_addDaysLabel.text intValue] == 99 ) {
    } else {
        [_minusButton setTitleColor:[UIColor colorNamed:@"Labels_primary_blue_white"] forState:UIControlStateNormal];
        [_plusButton setTitleColor:[UIColor colorNamed:@"Labels_primary_blue_white"] forState:UIControlStateNormal];
        int newCount = [_addDaysLabel.text intValue] + 1;
        _addDaysLabel.text = [NSString stringWithFormat:@"%d", newCount];
        _generalCount = _generalCount +1;
        if (newCount == [_lastCaptureDaysLabel.text intValue]) {
            [_nextButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
            [_nextButton setUserInteractionEnabled:NO];
        } else {
            if (newCount == 99) {
                [_plusButton setTitleColor:[UIColor colorNamed:@"Vacaciones_Text_Soft"] forState:UIControlStateNormal];
            }
        }
    }
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)nextAction:(id)sender {
    [hud showInView:self.view animated:YES];
    // Motivos: se piden al nuevo catálogo de xapi-vacaciones-v2 (GET /catalog/reasons)
    // en lugar del endpoint legado de RHConecta.
    [self loadCatalogReasons];
}

-(void)loadCatalogReasons {
    [ManagerHolidaysWS getVacationReasonsWithSuccessBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if ([responseData.status isEqualToString:@"ERROR"]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    [self backNavigation];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            });
            return;
        }
        // Nuevo formato: data.response es un array plano [{id, nombre}, ...] (no anidado en "motivos").
        id responseRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
        NSArray *reasonsArray = [responseRaw isKindOfClass:[NSArray class]] ? (NSArray *)responseRaw : @[];
        NSMutableArray *resultsMotive = [[NSMutableArray alloc] init];
        for (id item in reasonsArray) {
            if (![item isKindOfClass:[NSDictionary class]]) continue;
            NSDictionary *dict = (NSDictionary *)item;
            AdditionalDaysVO *vo = [[AdditionalDaysVO alloc] init];
            id idRaw = dict[@"id"];
            vo.idu_motivo = [idRaw isKindOfClass:[NSNumber class]] ? [idRaw intValue] : [[NSString stringWithFormat:@"%@", idRaw] intValue];
            id nombreRaw = dict[@"nombre"];
            vo.nom_motivo = [nombreRaw isKindOfClass:[NSString class]] ? nombreRaw : [NSString stringWithFormat:@"%@", nombreRaw];
            [resultsMotive addObject:vo];
        }
        listItems = resultsMotive;
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self->_selectTableView reloadData];
            [self showMotiveView];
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

- (IBAction)reasonCancelAction:(id)sender {
    currentIndexPath = nil;
    _optionName = @"";
    [_reasonAcceptButton setUserInteractionEnabled:NO];
    [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    [_reasonTextView setUserInteractionEnabled:NO];
    _reasonTextView.text = @"";
    [_reasonTextView setTextColor:[UIColor colorNamed:@"Vacaciones_Text_Soft"]];
    [self setTextViewVisible:NO];
    [self hideMotiveView];
}

- (IBAction)reasonSendAction:(id)sender {
    NSString *comments = _reasonTextView.text;
    if ([comments containsString:@"Escribe el motivo aquí"]) {
        comments = @"";
    }
    int lastCaptureValue = [_lastCaptureDaysLabel.text intValue];
    int actualValue = [_addDaysLabel.text intValue];
    int delta = actualValue - lastCaptureValue;
    NSString *sendValue = [NSString stringWithFormat:@"%d", delta];
    NSString *personNumber = _workerVO.num_empleado > 0
        ? [NSString stringWithFormat:@"%d", _workerVO.num_empleado]
        : _workerVO.personId;
    // HDL necesita el AssignmentNumber (E…), no el assignmentId; sapi-oracle lo vuelve a tomar de Oracle.
    NSString *assignmentNumber = _workerVO.assignmentNumber.length > 0
        ? _workerVO.assignmentNumber
        : [NSString stringWithFormat:@"E%d", _workerVO.num_empleado];
    NSString *personId = _workerVO.personId ?: @"";
    NSString *numGerente = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [self sendHolidayBalance:personNumber
            assignmentNumber:assignmentNumber
                       value:sendValue
                    personId:personId
                  numGerente:numGerente
                   iduMotivo:_idu_motivo
                   desMotivo:_optionName
                desOtroMotivo:comments];
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                   [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0]    animated:YES completion:nil];
    }
}

//LLAMADO AL SERVICIO
-(void)startService {
//    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    NSString *employNumber = [NSString stringWithFormat:@"%d", _workerVO.num_empleado];
    [self managerAdditionalDays:employNumber option:@"15" managerNumber:nil additionalDays:nil comment:nil otherComment:nil];
}

-(void)managerAdditionalDays:(NSString *)employeNumber option:(NSString *)optionNumber managerNumber:(NSString *)managerNumber additionalDays:(NSString *)additionalDays comment:(NSString *)comment otherComment:(NSString *)otherComment {
    [ManagerHolidaysWS managerAdditionalDays:employeNumber option:optionNumber managerNumber:managerNumber additionalDays:additionalDays comment:comment otherComment:otherComment successBlock:^(id data) {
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
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            if ([optionNumber isEqualToString:@"15"]) {
                id responseRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSDictionary *responseDict = nil;
                if ([responseRaw isKindOfClass:[NSArray class]] && [(NSArray *)responseRaw count] > 0) {
                    responseDict = ((NSArray *)responseRaw)[0];
                } else if ([responseRaw isKindOfClass:[NSDictionary class]]) {
                    responseDict = (NSDictionary *)responseRaw;
                }
                AdditionalDaysVO *additionalVO = [[AdditionalDaysVO alloc] init];
                if (responseDict) {
                    additionalVO = [Parser tryParseData:responseDict toObjectOfClass:[AdditionalDaysVO class]];
                }
                
                _dayCount = additionalVO.nun_diasadicionales;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                    if (additionalVO.nun_diasadicionales == 0) {
                        [hud dismiss];
                        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:[Utils messageOrDefault:additionalVO.des_mensaje fallback:@"El colaborador no tiene días adicionales disponibles."] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                    } else {
                        [_minusButton setTitleColor:[UIColor colorNamed:@"Vacaciones_Blue_Button"] forState:UIControlStateNormal];
                    }
                });
            } else {
                id responseRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSArray *responseArray = nil;
                if ([responseRaw isKindOfClass:[NSArray class]]) {
                    responseArray = (NSArray *)responseRaw;
                } else if ([responseRaw isKindOfClass:[NSDictionary class]]) {
                    responseArray = @[(NSDictionary *)responseRaw];
                }
                NSMutableArray *resultsMotive = [[NSMutableArray alloc] init];
                for (id responseItem in responseArray) {
                    if (![responseItem isKindOfClass:[NSDictionary class]]) continue;
                    NSArray *motiveArray = [(NSDictionary *)responseItem objectForKey:@"motivos"];
                    if (![motiveArray isKindOfClass:[NSArray class]]) continue;
                    for (id motiveDict in motiveArray) {
                        AdditionalDaysVO *additionalVO = [Parser tryParseData:motiveDict toObjectOfClass:[AdditionalDaysVO class]];
                        [resultsMotive addObject:additionalVO];
                    }
                }
                listItems = resultsMotive;
                dispatch_async(dispatch_get_main_queue(), ^{
                    [hud dismiss];
                    [self->_selectTableView reloadData];
                    [self showMotiveView];
                });
            }
            
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        NSString *serverMessage = [Utils extractVacationsErrorMessage:error];
        NSString *alertMessage = serverMessage.length > 0 ? serverMessage : @"Servicio no disponible en este momento, intente más tarde";
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:alertMessage titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)sendHolidayBalance:(NSString *)personNumber assignmentNumber:(NSString *)assignmentNumber value:(NSString *)value personId:(NSString *)personId numGerente:(NSString *)numGerente iduMotivo:(NSInteger)iduMotivo desMotivo:(NSString *)desMotivo desOtroMotivo:(NSString *)desOtroMotivo {
    [hud showInView:self.view animated:YES];
    [ManagerHolidaysWS addHolidayBalance:personNumber assignmentNumber:assignmentNumber value:value personId:personId numGerente:numGerente iduMotivo:iduMotivo desMotivo:desMotivo desOtroMotivo:desOtroMotivo successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_addedDays = [value intValue];
            NSString *message = @"Días adicionales agregados correctamente";
            AlertWithdrawSavingsViewController *alertPrint = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
            [alertPrint restartView];
            alertPrint.modalPresentationStyle = UIModalPresentationCustom;
            [self presentViewController:alertPrint animated:YES completion:nil];
            [alertPrint setAcceptBlock:^{ [self backToView]; }];
            [alertPrint hideTexts];
            alertPrint.messageLabel.text = message;
            [alertPrint.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
            UIFont *font = alertPrint.messageLabel.font;
            alertPrint.messageLabel.font = [font fontWithSize:IS_IPHONE_5 ? 11 : 12];
            [hud dismiss];
        });
    } errorBlock:^(id error) {
        [hud dismiss];
        NSString *serverMessage = [Utils extractVacationsErrorMessage:error];
        NSString *alertMessage = serverMessage.length > 0 ? serverMessage : @"Servicio no disponible en este momento, intente más tarde";
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:alertMessage titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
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

-(void)showMotiveView {
    [UIView transitionWithView:self.view duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    animations:^ {
                        [_addView setHidden:YES];
                        [_motiveView setHidden:NO];
                        
                    }
                    completion:^(BOOL finished){
                        if (finished) {
                            
                        }
                       // //NSLog(@"Animations completed.");
                        // do something…
                    }];
}

-(void)hideMotiveView {
    [UIView transitionWithView:self.view duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromRight
                    animations:^ {
                        [_addView setHidden:NO];
                        [_motiveView setHidden:YES];
                        
                    }
                    completion:^(BOOL finished){
                        if (finished) {
                            
                        }
                        ////NSLog(@"Animations completed.");
                        // do something…
                    }];
}


#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return listItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section < (NSInteger)listItems.count) {
        AdditionalDaysVO *option = listItems[indexPath.section];
        // Coincide con el ancho al que expandimos el label en cellForRow (contentView.width - 16 - 50).
        CGFloat labelWidth = _selectTableView.frame.size.width - 66;
        CGRect rect = [option.nom_motivo boundingRectWithSize:CGSizeMake(labelWidth, CGFLOAT_MAX)
                                                      options:NSStringDrawingUsesLineFragmentOrigin
                                                   attributes:@{NSFontAttributeName: [UIFont fontWithName:@"Circular-Book" size:16] ?: [UIFont systemFontOfSize:16]}
                                                      context:nil];
        return MAX(47, ceil(rect.size.height) + 24);
    }
    return 47;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _selectTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 3.0;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.0;
}

-(void)setTextViewVisible:(BOOL)visible {
    if (!_textViewHeightConstraint) return;
    [UIView animateWithDuration:0.2 animations:^{
        _textViewHeightConstraint.constant = visible ? 60 : 0;
        _reasonTextView.hidden = !visible;
        [_motiveView layoutIfNeeded];
    }];
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    AdditionalDaysVO *option = listItems[indexPath.section];
    EmploymentLettersIconTableViewCell *cell = (EmploymentLettersIconTableViewCell *)[_selectTableView cellForRowAtIndexPath: indexPath];
    if (indexPath != currentIndexPath) {
        EmploymentLettersIconTableViewCell *newCell = (EmploymentLettersIconTableViewCell *)[_selectTableView cellForRowAtIndexPath: currentIndexPath];
        newCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        currentIndexPath = indexPath;
        [_reasonAcceptButton setUserInteractionEnabled:YES];
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        _optionName = option.nom_motivo;
        _idu_motivo = option.idu_motivo;
        [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        _reasonTextView.text = @"";
        [_reasonTextView setTextColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
    } else {
        [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        currentIndexPath = nil;
        [_reasonAcceptButton setUserInteractionEnabled:NO];
        cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        _optionName = @"";
        if ([option.nom_motivo containsString:@"Otro"]) {
            [_reasonAcceptButton setUserInteractionEnabled:NO];
            [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
            [_reasonTextView setUserInteractionEnabled:YES];
            _reasonTextView.text = @"";
            [_reasonTextView setTextColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
            [_reasonTextView setUserInteractionEnabled:NO];
        }
    }
    
    BOOL showTextView = [option.nom_motivo containsString:@"Otro"] && currentIndexPath != nil;
    if (showTextView) {
        [_reasonAcceptButton setUserInteractionEnabled:NO];
        _reasonTextView.text = @"Escribe el motivo aquí";
        [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        [_reasonTextView setUserInteractionEnabled:YES];
    } else {
        [_reasonTextView setUserInteractionEnabled:NO];
    }
    [self setTextViewVisible:showTextView];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"EmploymentLettersIconTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    EmploymentLettersIconTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[EmploymentLettersIconTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    AdditionalDaysVO *option = listItems[position];
    listCell.selectCellLabel.text = option.nom_motivo;
    listCell.selectCellLabel.numberOfLines = 2;
    listCell.selectCellLabel.lineBreakMode = NSLineBreakByWordWrapping;
    // El XIB tiene el label con width=204 fijo (autoresizingMask). Lo expandimos al ancho real
    // del contentView para que textos como "Dias pendientes ano anterior" quepan en 2 líneas.
    CGRect labelFrame = listCell.selectCellLabel.frame;
    labelFrame.size.width = MAX(labelFrame.size.width, listCell.contentView.frame.size.width - labelFrame.origin.x - 50);
    listCell.selectCellLabel.frame = labelFrame;
    listCell.selectCellLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    // Centrar el check verticalmente respecto al texto (para nombres de 2 líneas no queda pegado arriba).
    UIView *checkSuper = listCell.selectCellImage.superview;
    if (checkSuper) {
        CGRect imgFrame = listCell.selectCellImage.frame;
        imgFrame.origin.y = (checkSuper.frame.size.height - imgFrame.size.height) / 2.0;
        listCell.selectCellImage.frame = imgFrame;
        listCell.selectCellImage.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;
    }
    if ([_optionName isEqualToString:option.nom_motivo]) {
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
    } else {
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
    }

    return listCell;
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    [_reasonTextView setTextColor:[UIColor colorNamed:@"Labels"]];
    if ([textView.text isEqualToString:@"Escribe el motivo aquí"]) {
        textView.text = @"";
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([textView isFirstResponder]) {
        if ([[[textView textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textView textInputMode] primaryLanguage]) {
            return NO;
        } else {
            return textView.text.length + (text.length - range.length) <= 200;
        }
    }
    return YES;
}

// Called when the UIKeyboardWillHideNotification is sent
- (void)registerForKeyboardNotifications {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardDidShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification object:nil];
}

- (void)keyboardWillShow:(NSNotification *)notification {
    CGSize keyboardSize = [[[notification userInfo] objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    
    float newVerticalPosition = -keyboardSize.height;
    
    [self moveFrameToVerticalPosition:newVerticalPosition forDuration:0.3f];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    [self moveFrameToVerticalPosition:0.0f forDuration:0.3f];
}


- (void)moveFrameToVerticalPosition:(float)position forDuration:(float)duration {
    CGRect frame = self.view.frame;
    frame.origin.y = position;
    
    [UIView animateWithDuration:duration animations:^{
        self.view.frame = frame;
    }];
}

-(void)backToView {
    [self dismissViewControllerAnimated:YES completion:nil];
    if (_addedDays != 0 && [delegate respondsToSelector:@selector(additionalDaysAdded:)]) {
        [delegate additionalDaysAdded:_addedDays];
    } else {
        [delegate closeModal];
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView{
    if (textView.text.length > 4) {
        [_reasonAcceptButton setUserInteractionEnabled:YES];
        [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
    } else {
        [_reasonAcceptButton setUserInteractionEnabled:NO];
        [_reasonAcceptButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    }
}

@end

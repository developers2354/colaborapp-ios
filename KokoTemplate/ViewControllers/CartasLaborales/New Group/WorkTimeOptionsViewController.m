//
//  WorkTimeOptionsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 8/31/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "WorkTimeOptionsViewController.h"
#import "EmploymentLettersIconTableViewCell.h"
#import "BenefitsStateCityVO.h"
#import "Payments.h"
#import "ActiveControlsPayOut.h"
#import "ManagerHolidayVO.h"
#define CELL_LIST_ID @"IconCell"

@interface WorkTimeOptionsViewController ()

@property (weak, nonatomic) IBOutlet UIView *optionsView;
@property (weak, nonatomic) IBOutlet UITableView *optionsTableView;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (strong, nonatomic) NSString *selectedString;
@property (strong, nonatomic) NSString *selectedManagerDepartmentId;
@property (assign) int stateCityID;
@property (nonatomic) BOOL checkSelected;
@property (nonatomic) NSIndexPath *currentSelectedPath;

@end

@implementation WorkTimeOptionsViewController
@synthesize delegate;

//VISTA MODAL PARA LAS OPCIONES A ESCOGER DENTRO DE UN TEXTFIELD

- (void)viewDidLoad {
    [super viewDidLoad];
    _selectedString = [[NSString alloc] init];
    _optionsTableView.delegate = self;
    _optionsTableView.dataSource = self;
    _optionsTableView.tableFooterView = [[UIView alloc] init];
    _optionsTableView.sectionHeaderHeight = 3;
    _optionsTableView.sectionFooterHeight = 0;
    if (_fromManagerList == YES) {
        [_okButton setUserInteractionEnabled:NO];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        _optionsTableView.contentInset = UIEdgeInsetsMake(8, 0, 0, 0);
    }
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [_optionsTableView performSelector:@selector(flashScrollIndicators) withObject:nil afterDelay:0];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _optionsView.layer.cornerRadius = 5;
    _optionsTableView.layer.cornerRadius = 5;
    _okButton.layer.cornerRadius = 20;
    _cancelButton.layer.cornerRadius = 20;
    
}

#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return _options.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_fromManagerList == YES) {
        ManagerHolidayVO *holidayVO = _options[indexPath.section];
        NSString *text = holidayVO.nom_centro;
        CGRect textRect = [text boundingRectWithSize:CGSizeMake(204, CGFLOAT_MAX)
                                            options:NSStringDrawingUsesLineFragmentOrigin
                                         attributes:@{NSFontAttributeName: [UIFont fontWithName:@"Circular-Book" size:16]}
                                            context:nil];
        return MAX(ceil(textRect.size.height) + 20, 44);
    }
    return 63;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _optionsTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 3.0;
}

-(UIView*)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    UIView *v = [[UIView alloc] init];
    v.backgroundColor = [UIColor clearColor];
    return v;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return _fromManagerList ? 0.0 : 28.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (_fromControl == YES) {
        EmploymentLettersIconTableViewCell *cell;
        if(_currentSelectedPath == nil) {
            cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
            _currentSelectedPath = indexPath;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
            ActiveControlsPayOut *stateListVO = [[ActiveControlsPayOut alloc] init];
            stateListVO = _options[indexPath.section];
            if (_idType == 1) {
                _selectedString = stateListVO.nom_centro;
                _stateCityID = [stateListVO.num_centro intValue];
            } else {
                _selectedString = stateListVO.nom_estatus_liq;
                _stateCityID = [stateListVO.idu_estatus_factura intValue];
            }
        } else if (_currentSelectedPath == indexPath){
            cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
            [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
            _selectedString = @"";
            _currentSelectedPath = nil;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            _selectedString = @"";
            _stateCityID = 0;
        } else {
            EmploymentLettersIconTableViewCell *preCell;
            preCell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
            preCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
            cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
            _currentSelectedPath = indexPath;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
            ActiveControlsPayOut *stateListVO = [[ActiveControlsPayOut alloc] init];
            stateListVO = _options[indexPath.section];
            if (_idType == 1) {
                _selectedString = stateListVO.nom_centro;
                _stateCityID = [stateListVO.num_centro intValue];
            } else {
                _selectedString = stateListVO.nom_estatus_liq;
                _stateCityID = [stateListVO.idu_estatus_factura intValue];
            }
        }
    } else {
        if (_fromBenefits == YES && _fromSavings != YES) {
            EmploymentLettersIconTableViewCell *cell;
            if(_currentSelectedPath == nil) {
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                BenefitsStateCityVO *stateListVO = [[BenefitsStateCityVO alloc] init];
                stateListVO = _options[indexPath.section];
                _selectedString = stateListVO.nombre;
                _stateCityID = stateListVO.id_es;
            } else if (_currentSelectedPath == indexPath){
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                _selectedString = @"";
                _currentSelectedPath = nil;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                _selectedString = @"";
                _stateCityID = 0;
            } else {
                EmploymentLettersIconTableViewCell *preCell;
                preCell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                preCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                BenefitsStateCityVO *stateListVO = [[BenefitsStateCityVO alloc] init];
                stateListVO = _options[indexPath.section];
                _selectedString = stateListVO.nombre;
                _stateCityID = stateListVO.id_es;
            }
        } else if (_fromBenefits == YES && _fromSavings == YES){
            EmploymentLettersIconTableViewCell *cell;
            if(_currentSelectedPath == nil) {
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                Payments *payment = [[Payments alloc] init];
                payment = _options[indexPath.section];
                _selectedString = payment.nom_retiro;
                _stateCityID = payment.clv_retiro;
            } else if (_currentSelectedPath == indexPath){
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                _selectedString = @"";
                _currentSelectedPath = nil;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                _selectedString = @"";
                _stateCityID = 0;
            } else {
                EmploymentLettersIconTableViewCell *preCell;
                preCell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                preCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                Payments *payment = [[Payments alloc] init];
                payment = _options[indexPath.section];
                _selectedString = payment.nom_retiro;
                _stateCityID = payment.clv_retiro;
            }
        } else if (_fromManagerList == YES) {
            EmploymentLettersIconTableViewCell *cell;
            if(_currentSelectedPath == nil) {
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                ManagerHolidayVO *stateListVO = [[ManagerHolidayVO alloc] init];
                stateListVO = _options[indexPath.section];
                _selectedString = stateListVO.nom_centro;
                _selectedManagerDepartmentId = [NSString stringWithFormat:@"%lld", stateListVO.num_centro];
                _stateCityID = (int)stateListVO.num_centro;
                [_okButton setUserInteractionEnabled:YES];
                [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
            } else if (_currentSelectedPath == indexPath){
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                _selectedString = @"";
                _selectedManagerDepartmentId = nil;
                _currentSelectedPath = nil;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                _stateCityID = 0;
                [_okButton setUserInteractionEnabled:NO];
                [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
            } else {
                EmploymentLettersIconTableViewCell *preCell;
                preCell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                preCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
                _currentSelectedPath = indexPath;
                cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
                ManagerHolidayVO *stateListVO = [[ManagerHolidayVO alloc] init];
                stateListVO = _options[indexPath.section];
                _selectedString = stateListVO.nom_centro;
                _selectedManagerDepartmentId = [NSString stringWithFormat:@"%lld", stateListVO.num_centro];
                _stateCityID = (int)stateListVO.num_centro;
                [_okButton setUserInteractionEnabled:YES];
                [_okButton setBackgroundColor:[UIColor colorWithRed:(0/255.f) green:(101/255.f) blue:(178/255.f) alpha:1]];
            }
        } else {
            EmploymentLettersIconTableViewCell *cell;
            if(_currentSelectedPath) {
                cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: _currentSelectedPath];
                [tableView deselectRowAtIndexPath:_currentSelectedPath animated:YES];
                _selectedString = @"";
                cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            }
            cell = (EmploymentLettersIconTableViewCell *)[_optionsTableView cellForRowAtIndexPath: indexPath];
            _currentSelectedPath = indexPath;
            cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
            if (_fromBenefits != YES) {
                _selectedString = cell.selectCellLabel.text;
            } else {
                BenefitsStateCityVO *stateListVO = [[BenefitsStateCityVO alloc] init];
                stateListVO = _options[indexPath.section];
                _selectedString = stateListVO.nombre;
                _stateCityID = stateListVO.id_es;
            }
        }
    }
}

-(void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)okAction:(id)sender {
    if ([_selectedString isEqualToString:@""]) {
//        [self dismissViewControllerAnimated:YES completion:nil];
    } else {
        if (_fromBenefits != YES && _fromSavings != YES && _fromControl != YES && _fromManagerList != YES) {
            [delegate getOption:_selectedString idType:_idType];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else if (_fromBenefits == YES && _fromSavings == YES && _fromControl != YES && _fromManagerList != YES) {
           [delegate getOption:_selectedString idType:_stateCityID];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else if (_fromControl == YES) {
            [delegate getOption:_selectedString idState:_stateCityID idType:_idType];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else if (_fromManagerList == YES) {
            NSString *delegateOption = (_selectedManagerDepartmentId.length > 0 && ![_selectedString containsString:@"TODOS"])
                ? [NSString stringWithFormat:@"%@ %@", _selectedManagerDepartmentId, _selectedString]
                : _selectedString;
            [delegate getOption:delegateOption idType:_stateCityID];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else {
            [delegate getOption:_selectedString idState:_stateCityID idType:_idType];
            [self dismissViewControllerAnimated:YES completion:nil];
        }
    }
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"EmploymentLettersIconTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    EmploymentLettersIconTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[EmploymentLettersIconTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    [listCell.lineView setHidden:YES];
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (_fromBenefits != YES && _fromSavings != YES && _fromControl != YES && _fromManagerList != YES) {
        listCell.selectCellLabel.text = _options[position];
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        [listCell.lineView setHidden:NO];
    } else if (_fromBenefits == YES && _fromSavings == YES) {
        Payments *payment = [[Payments alloc] init];
        payment = _options[position];
        listCell.selectCellLabel.text = payment.nom_retiro;
        if([_selectedString isEqualToString:listCell.selectCellLabel.text]) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        } else {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
    } else if (_fromControl == YES) {
        ActiveControlsPayOut *activeVO = [[ActiveControlsPayOut alloc] init];
        activeVO = _options[position];
        listCell.selectCellLabel.text = activeVO.nom_centro;
        if (_idType == 1) {
            if ([listCell.selectCellLabel.text containsString:@"TODOS"]) {
            } else {
                listCell.selectCellLabel.text = [NSString stringWithFormat:@"%@ %@", activeVO.num_centro, activeVO.nom_centro];
            }
        } else {
            listCell.selectCellLabel.text = activeVO.nom_estatus_liq;
        }
        if([_selectedString isEqualToString:listCell.selectCellLabel.text]) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        } else {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
    } else if (_fromManagerList == YES) {
        ManagerHolidayVO *holidayVO = [[ManagerHolidayVO alloc] init];
        holidayVO = _options[position];
        NSString *labelText = holidayVO.nom_centro;
        listCell.selectCellLabel.text = labelText;
        listCell.selectCellLabel.numberOfLines = 0;
        listCell.selectCellLabel.lineBreakMode = NSLineBreakByWordWrapping;
        listCell.selectCellLabel.adjustsFontSizeToFitWidth = NO;
        if ([_selectedString isEqualToString:labelText]) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        } else {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        
    } else {
        BenefitsStateCityVO *stateListVO = [[BenefitsStateCityVO alloc] init];
        stateListVO = _options[position];
        listCell.selectCellLabel.text = stateListVO.nombre;
        if([_selectedString isEqualToString:listCell.selectCellLabel.text]) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        } else {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        
    }
      
    return listCell;
}

-(void)restartView {
    [self.view setNeedsDisplay];
}

@end

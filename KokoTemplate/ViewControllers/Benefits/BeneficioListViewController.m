//
//  BeneficioListViewController.m
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BeneficioListViewController.h"
#import "BenefitsCategoryListTableViewCell.h"
#import "BeneficiosCuponModalViewController.h"
#import "BenefitsCupponListVO.h"
#import "BenefitsListCollectionViewCell.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageDownloader.h>

#define CELL_LIST_ID @"BenefitsListCollectionCell"

@interface BeneficioListViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray*cupponItems;
    NSMutableArray*imageSizeItems;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
}

@property (weak, nonatomic) IBOutlet UILabel *beneficiosHeaderLabel;
@property (weak, nonatomic) IBOutlet UILabel *categoryTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *subtitleCategoryLabel;
@property (weak, nonatomic) IBOutlet UITableView *benefitsCuponTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UICollectionView *cuponsCollectionView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation BeneficioListViewController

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
    cupponItems = [[NSMutableArray alloc] init];
    _categoryTitleLabel.text = _categoryTitle;
    _subtitleCategoryLabel.text = _categoryDescription;
    
    _cuponsCollectionView.dataSource = self;
    _cuponsCollectionView.delegate = self;
    [_cuponsCollectionView registerNib:[UINib nibWithNibName:@"BenefitsListCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"BenefitsListCollectionCell"];
    [self setStyles];
    //SE LLAMA AL PARAMETROS Y LA VALIDACIÓN DE SI INGRESO POR BUSQUEDA
    if ([_searchData count] > 0) {
        for(int i=0;i<_searchData.count;i++) {
            BenefitsCupponListVO *benefitsCupponSeachVO = _searchData[i];
           [cupponItems addObject:benefitsCupponSeachVO];
        }
        
        [hud dismiss];
    } else {
        [self serviceParams:@"4" state:_stateString city:_cityString service:_keyService company:nil search:nil latitud:nil longitude:nil];
    }
    manager = [SDWebImageDownloader sharedDownloader];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    [manager setValue:[NSString stringWithFormat:@"Bearer %@", token ]  forHTTPHeaderField:@"Authorization"];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Beneficios lista"];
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

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}


#pragma mark - UItableview delegates
//DELEGADOS DE TABLEVIEW

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return  cupponItems.count;
}

- (nonnull __kindof UICollectionViewCell *)collectionView:(nonnull UICollectionView *)collectionView cellForItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath withTableView:collectionView];
}

//Configuracion de la celda
-(UICollectionViewCell *)getCellForTableView:(NSIndexPath *)indexPath withTableView:(UICollectionView *)collectioView {
    BenefitsListCollectionViewCell * cell = [collectioView dequeueReusableCellWithReuseIdentifier:CELL_LIST_ID forIndexPath:indexPath];
    cell.contentView.layer.cornerRadius = 6;
    cell.contentView.layer.masksToBounds = YES;
    //cell.layer.shadowColor = [UIColor colorNamed:@"Labels"].CGColor;
    cell.layer.shadowOffset = CGSizeMake(1, 2);
    cell.layer.shadowOpacity = 0.5;
    cell.layer.shadowRadius = 6;
    cell.clipsToBounds = NO;
    cell.layer.masksToBounds = NO;
    
    BenefitsCupponListVO *benefits = cupponItems[indexPath.row];
    NSString *descount = [NSString stringWithFormat:@"%@", benefits.descuento];
    cell.discountLabel.text = descount;

    NSString *urlString = [NSString stringWithFormat:@"%@", benefits.ruta];
    NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
    NSURL *url = [NSURL URLWithString:webStringURL];
    
    // Crear una configuración de imagen
     // Verificar si la imagen está en la caché
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];

    if (imageInCache) {
        // La imagen está en la caché, cargarla desde allí
        [cell.benefitCuponLogoImage sd_setImageWithURL:url
                       placeholderImage:[UIImage imageNamed:@"imgBeneficiosPlaceholder"]];
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 NSLog(@"finish... loading image %@",benefits.ruta);
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [cell.benefitCuponLogoImage setImage:image];
               
             } else {
                 NSLog(@"%@ : flowing-Url:- %@", error, urlString);
             }
        }];
    }    
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BeneficiosCuponModalViewController *modalView = [[BeneficiosCuponModalViewController alloc] initWithNibName:@"BeneficiosCuponModalViewController" bundle:[NSBundle mainBundle]];
    modalView.delegate = self;
    BenefitsCupponListVO *benefits = cupponItems[indexPath.row];
    modalView.keyService = _keyService;
    modalView.idEmpresa = [NSString stringWithFormat:@"%d", benefits.idEmpresa];
    modalView.stateString = _stateString;
    modalView.cityString = _cityString;
    modalView.modalPresentationStyle = UIModalPresentationFullScreen;
    modalView.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:modalView animated:YES completion:nil];
}

//LLAMADO AL SERVICIO
-(void)serviceParams:(NSString*)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude {
    [BenefitsMainWSFacade beneficiosMain:requestNumber state:stateNumber city:cityNumber service:keyService company:companyID search:searchText latitud:latitud longitude:longitude successBlock:^(id data) {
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
            NSMutableArray *results = [[NSMutableArray alloc] init];
            NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSMutableArray *result = [responseDict objectForKey:@"Beneficios"];
            
            if (result && ![result isKindOfClass:[NSNull class]]) {
                for(int i=0;i<result.count;i++) {
                    BenefitsCupponListVO *benefitsCcupponVO = [[BenefitsCupponListVO alloc] init];
                    benefitsCcupponVO = [Parser tryParseData:result[i] toObjectOfClass:[BenefitsCupponListVO class]];
                    [results addObject:benefitsCcupponVO];
                }
            }
            cupponItems = results;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [_cuponsCollectionView reloadData];
                [hud dismiss];
            });
        }
     } errorBlock:^(id error) {
         [hud dismiss];
         [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
             [self backNavigation];
         } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
     }];
}

-(void)setStyles {
    //_headerView.layer.shadowColor = [UIColor colorNamed:@"Labels"].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

-(void)backNavigation {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - BenefitsCuppon Delegate

-(void)expireSession {
    LogOutHelper *navigation = [[LogOutHelper alloc] init];
    [navigation logOutNavigation:self.navigationController];
}

@end

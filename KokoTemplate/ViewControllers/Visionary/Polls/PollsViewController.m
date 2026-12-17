//
//  PollsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "PollsViewController.h"
#import "PollsWSFacade.h"
#import "PollsVO.h"
#import "PollsAnswerVO.h"
#import "PollsTableViewCell.h"
#define CELL_LIST_ID @"cellVisionary"

@interface PollsViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray *pollItems;
    NSMutableArray *sendDict;
    NSMutableArray *selectedCell;
    NSIndexPath *currentIndexPath;
    PollsVO *headerVO;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion ;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UITableView *pollsTableView;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (weak, nonatomic) IBOutlet UIButton *sendButton;
@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;
@property (weak, nonatomic) IBOutlet UIView *thanksView;
@property (weak, nonatomic) IBOutlet UILabel *questionNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *questionTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *questionLabel;
@property (strong, nonatomic) NSString *selectedValueAnswer;
@property (weak, nonatomic) IBOutlet UIView *thankViewContent;
@property(nonatomic) int questionNumber;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic) BOOL firstOn;

@end

@implementation PollsViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    seccion = @"20";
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
    // Do any additional setup after loading the view.
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    //SE LLAMA AL SERVICIO DE ENCUESTAS
    [self connected];
    _questionNumber = 0;
    headerVO = [[PollsVO alloc] init];
    pollItems = [[NSMutableArray alloc] init];
    sendDict = [[NSMutableArray alloc] init];
    _selectedValueAnswer = [[NSString alloc] init];
    selectedCell = [[NSMutableArray alloc] init];
    _pollsTableView.dataSource = self;
    _pollsTableView.delegate = self;
    _pollsTableView.tableFooterView = [[UIView alloc] init];
    [_sendButton setHidden:YES];
    [_nextButton setHidden:YES];
    [_thanksView setHidden:YES];
    UITapGestureRecognizer *tapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTapFrom:)];
    [_thankViewContent addGestureRecognizer:tapGestureRecognizer];
}

#pragma mark - IBActions
//ACCIONES DE BOTONES
- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)nextAction:(id)sender {
    //SIGUIENTE PREGUNTA
    [self setUpDataSelected];
}

- (IBAction)sendAction:(id)sender {
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        [self setUpDataSelected];
        [_questionNumberLabel setHidden:YES];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self serviceParams:idUser option:@"2" answers:sendDict];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [hud dismiss];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Encuestas"];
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

//CONFIGURACIÓN SIGUIENTE PREGUNTA
-(void)setUpDataSelected {
    NSArray *valueArray = [_selectedValueAnswer componentsSeparatedByString:@"/"];
    NSString *questionString = valueArray[0];
    NSString *valueString = valueArray[1];
    
    questionString = [questionString stringByReplacingOccurrencesOfString:@"/" withString:@""];
    valueString = [valueString stringByReplacingOccurrencesOfString:@"/" withString:@""];
    
    NSString *answers = [NSString stringWithFormat:@"preg_%d_%@_%@", headerVO.idu_encuesta, questionString, valueString];
    
    NSMutableDictionary *dictValues = [[NSMutableDictionary alloc] init];
    [dictValues setObject:answers forKey:@"id"];
    [dictValues setObject:valueString forKey:@"value"];
    [sendDict addObject:dictValues];
    _selectedValueAnswer = @"";
    currentIndexPath = nil;
    _questionNumber = _questionNumber + 1;
    [selectedCell removeAllObjects];
    if (_questionNumber == pollItems.count) {
        [_sendButton setHidden:NO];
    } else {
        float totalProgress = (float)pollItems.count;
        float sumProgress = _questionNumber+1;
        float progress = sumProgress / totalProgress;
        [_progressBar setProgress:progress];
        [_pollsTableView reloadData];
    }
    _questionNumberLabel.text = [NSString stringWithFormat:@"pregunta %d de %lu", _questionNumber+1, (unsigned long)pollItems.count];
    [_nextButton setHidden:YES];
}

#pragma mark - UItableview delegates
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (_firstOn != YES) {
        return 0;
    } else {
        PollsAnswerVO *pollsAnswersVO = pollItems[_questionNumber];
        NSArray *numberOfQuestion = [pollsAnswersVO.des_respuetascuestionario componentsSeparatedByString:@"||"];
        return numberOfQuestion.count;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _pollsTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (![selectedCell containsObject:currentIndexPath]) {
        [_nextButton setHidden:NO];
        if (currentIndexPath != nil) {
            PollsTableViewCell *previousCell = (PollsTableViewCell *)[_pollsTableView cellForRowAtIndexPath: currentIndexPath];
            previousCell.imageView.image = [UIImage imageNamed:@"ic_radius_uncheck"];
        }
        PollsTableViewCell *cell = (PollsTableViewCell *)[_pollsTableView cellForRowAtIndexPath: indexPath];
        cell.imageView.image    = [UIImage imageNamed:@"ic_radius_check"];
        currentIndexPath = indexPath;
        PollsAnswerVO *pollsAnswersVO = pollItems[_questionNumber];
        NSArray *numberOfQuestion = [pollsAnswersVO.des_respuetascuestionario componentsSeparatedByString:@"||"];
        NSString *preAnswer = numberOfQuestion[indexPath.section];
        NSArray *arrayClean = [preAnswer componentsSeparatedByString:@"^"];
        NSString *textClean = arrayClean[0];
        textClean = [textClean stringByReplacingOccurrencesOfString:@"^" withString:@""];
        textClean = [textClean stringByReplacingOccurrencesOfString:@"||" withString:@""];
        textClean = [NSString stringWithFormat:@"%d/%@", pollsAnswersVO.idu_pregunta, textClean];
        _selectedValueAnswer = textClean;
        if (_questionNumber + 1 == pollItems.count) {
            [_sendButton setHidden:NO];
            [_nextButton setHidden:YES];
        }
    }
    
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    PollsTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[PollsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    PollsAnswerVO *pollsAnswersVO = pollItems[_questionNumber];
    _questionLabel.text  = pollsAnswersVO.des_contenido;
    NSArray *numberOfQuestion = [pollsAnswersVO.des_respuetascuestionario componentsSeparatedByString:@"||"];
    
    NSString *preAnswer = numberOfQuestion[position];
    NSArray *arrayClean = [preAnswer componentsSeparatedByString:@"^"];
    NSString *textClean = arrayClean[1];
    textClean = [textClean stringByReplacingOccurrencesOfString:@"^" withString:@""];
    textClean = [textClean stringByReplacingOccurrencesOfString:@"||" withString:@""];
    listCell.textLabel.text  = textClean;
    listCell.textLabel.font  = [UIFont fontWithName:@"Roboto-Bold" size:15.0];
    listCell.imageView.image = [UIImage imageNamed:@"ic_radius_uncheck"];
    
    return listCell;
}

#pragma mark - Services

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self serviceParams:idUser option:@"1" answers:nil];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
             [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

//LLAMADO AL SERVICIO
-(void)serviceParams:(NSString*)employeNumber option:(NSString *)optionNumber answers:(NSMutableArray*)answers {
    [PollsWSFacade pollsServices:(NSString *)employeNumber option:(NSString *)optionNumber answers:(NSMutableArray*)answers successBlock:^(id data) {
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
            _firstOn = YES;
            if ([optionNumber isEqualToString:@"2"]) {
                [hud dismiss];
                [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"CHECK_POLL"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [_thanksView setHidden:NO];
            } else {
                NSString *message = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"mensaje"];
                if (message == nil) {
                    NSMutableArray *results = [[NSMutableArray alloc] init];
                    NSMutableArray *header = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Encabezado"];
                    NSMutableArray *pollsArray = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Encuesta"];
                    headerVO = [Parser tryParseData:header toObjectOfClass:[PollsVO class]];
                    _questionTitleLabel.text = headerVO.des_encabezado;
                    
                    for(int i=0;i<pollsArray.count;i++) {
                        PollsAnswerVO *pollsAnswersVO = [[PollsAnswerVO alloc] init];
                        pollsAnswersVO = [Parser tryParseData:pollsArray[i] toObjectOfClass:[PollsAnswerVO class]];
                        [results addObject:pollsAnswersVO];
                    }
                    pollItems = results;
                    float totalProgress = (float)pollItems.count;
                    float sumProgress = _questionNumber+1;
                    float progress = sumProgress / totalProgress;
                    _questionNumberLabel.text = [NSString stringWithFormat:@"pregunta %d de %lu", _questionNumber+1, (unsigned long)pollItems.count];
                    [_progressBar setProgress:progress];
                    [_pollsTableView reloadData];
                    GeneralTimer *timer = [[GeneralTimer alloc] init];
                    [timer startTimer];
                   
                    [[NSUserDefaults standardUserDefaults] synchronize];
                } else {
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^ {
                        [delegate changePollUI];
                        [self dismissViewControllerAnimated:YES completion:nil];
                    } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"CHECK_POLL"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                }
            }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

//SE OCULTA ENCUESTA.
- (void) handleTapFrom: (UITapGestureRecognizer *)recognizer {
    [delegate changePollUI];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

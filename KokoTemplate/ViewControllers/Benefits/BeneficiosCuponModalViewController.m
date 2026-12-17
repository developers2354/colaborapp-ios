//
//  BeneficiosCuponModalViewController.m
//  KokoTemplate
//
//  Created by Sergio on 10/25/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BeneficiosCuponModalViewController.h"
#import "BenefitsCupponVO.h"
#import "BenefitsAdCuppon.h"
#import "BenefitsCodeWSFacade.h"
#import "BenefitsCodeVO.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageDownloader.h>
@interface BeneficiosCuponModalViewController () {
    YBHud *hud;
    NSMutableArray*cupponItems;
    SDWebImageDownloader *manager;
}

@property (weak, nonatomic) IBOutlet UIView *backgroundView;
@property (weak, nonatomic) IBOutlet UIButton *adButton;
@property (weak, nonatomic) IBOutlet UIImageView *logoImage;
@property (weak, nonatomic) IBOutlet UIImageView *fullViewImage;
@property (weak, nonatomic) IBOutlet UILabel *percentageLabel;
@property (weak, nonatomic) IBOutlet UIView *mainView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *mainViewTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *mainViewBottonConstraint;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollImage;

@property (weak, nonatomic) IBOutlet UIView *ticketView;

@property (weak, nonatomic) IBOutlet UIView *mainTicketView;
@property (weak, nonatomic) IBOutlet UILabel *infoLabel;
@property (weak, nonatomic) IBOutlet UILabel *descountLabel;
@property (weak, nonatomic) IBOutlet UIImageView *cuponImage;

@property (weak, nonatomic) IBOutlet UILabel *circle1Ticket;
@property (weak, nonatomic) IBOutlet UILabel *circle2Ticket;
@property (weak, nonatomic) IBOutlet UITextView *infoTextView;
@property (weak, nonatomic) IBOutlet UILabel *lessInfoLabel;
@property (weak, nonatomic) IBOutlet UIView *ticketCuponView;
@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet UIScrollView *testScroll;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *publicityButtonBottomConstraint;
@property (weak, nonatomic) IBOutlet UIButton *codeButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *codeButtonHeight;
@property (nonatomic) BOOL codeOn;
@property (weak, nonatomic) IBOutlet UIImageView *ticketImage;
@property (weak, nonatomic) IBOutlet UILabel *porcetangeLabel;
@property (weak, nonatomic) IBOutlet UILabel *codeLabel;
@property (weak, nonatomic) IBOutlet UILabel *codeInfo;
@property (weak, nonatomic) IBOutlet UILabel *descountPorcentageLabel;

@end

@implementation BeneficiosCuponModalViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    [self hideViewItems];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _mainView.layer.cornerRadius = 5;
    _adButton.layer.cornerRadius = 5;
    _codeButton.layer.cornerRadius = 5;
    _scrollImage.minimumZoomScale=1;
    _scrollImage.maximumZoomScale=6.0;
//    _scrollImage.contentSize=CGSizeMake(1280, 960);
    [_scrollImage setContentSize:CGSizeMake(_scrollImage.contentSize.height, _fullViewImage.frame.origin.y + _fullViewImage.frame.size.height+35 )];
    _scrollImage.delegate = self;
    [_scrollImage setUserInteractionEnabled:NO];
    _codeButtonHeight.constant = 0;
    _publicityButtonBottomConstraint.constant = 24;
    if (IS_IPHONE_5) {
        _mainViewTopConstraint.constant = 50;
        _mainViewBottonConstraint.constant = 50;
        UIFont *font = _percentageLabel.font;
        _percentageLabel.font = [font fontWithSize:18];
    }
    
    _infoTextView.delegate = self;
    //_infoTextView.textColor = [UIColor colorNamed:@"Labels"];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.backgroundView addGestureRecognizer:tapper];
    
    UIGestureRecognizer *tapperInfo;
    tapperInfo = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleInfoTap:)];
    tapperInfo.cancelsTouchesInView = NO;
    [_infoLabel addGestureRecognizer:tapperInfo];
    
    UIGestureRecognizer *tapperLessInfo;
    tapperLessInfo = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleLessInfoTap:)];
    tapperLessInfo.cancelsTouchesInView = NO;
    [_lessInfoLabel addGestureRecognizer:tapperLessInfo];
    
    UIGestureRecognizer *tappCopy;
    tappCopy = [[UILongPressGestureRecognizer alloc]
              initWithTarget:self action:@selector(copyCodeTap:)];
    tappCopy.cancelsTouchesInView = NO;
    [_codeLabel addGestureRecognizer:tappCopy];
    manager = [SDWebImageDownloader sharedDownloader];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    [manager setValue:[NSString stringWithFormat:@"Bearer %@", token ]  forHTTPHeaderField:@"Authorization"];
//    UIBezierPath *path = [UIBezierPath bezierPath];
    //LLAMADO AL SERVICIO
    [self serviceParams:@"5" state:_stateString city:_cityString service:_keyService company:_idEmpresa search:nil latitud:nil longitude:nil];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _ticketView.clipsToBounds = YES;
    [_ticketView.layer setCornerRadius:10];
    _mainView.clipsToBounds = YES;
    [_mainView.layer setCornerRadius:10];
    _lessInfoLabel.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.70f].CGColor;
    _lessInfoLabel.layer.shadowOffset = CGSizeMake(1, 2);
    _lessInfoLabel.layer.shadowOpacity = 1;
    _lessInfoLabel.layer.shadowRadius = 5;
    
    _mainTicketView.clipsToBounds = YES;
    _mainTicketView.layer.cornerRadius = 10;
}


//ACCIONES DE BOTONES.
- (IBAction)closeAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)showAdAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self adCompany:@"7" state:nil city:nil service:nil company:_idEmpresa search:nil latitud:nil longitude:nil];
}

//Accion para desaparecer el modal al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)codeAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self codeService:@"1" company:_idEmpresa idUser:[NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente]];
}

- (void)handleInfoTap:(UITapGestureRecognizer *) sender {
    [_mainTicketView setHidden:YES];
    [_infoTextView setHidden:NO];
    [_adButton setHidden:NO];
    [_mainView setHidden:NO];
    if (_codeOn == YES) {
        _codeButtonHeight.constant = 48;
        [_codeButton setUserInteractionEnabled:YES];
        [_codeButton setHidden:NO];
        _publicityButtonBottomConstraint.constant = 89;
    }
}

- (void)handleLessInfoTap:(UITapGestureRecognizer *) sender {
    [_mainTicketView setHidden:NO];
    [_infoTextView setHidden:YES];
    [_adButton setHidden:YES];
    [_mainView setHidden:YES];
    _codeButtonHeight.constant = 0;
    [_codeButton setUserInteractionEnabled:NO];
    [_codeButton setHidden:YES];
    _publicityButtonBottomConstraint.constant = 24;
    [_codeLabel setHidden:YES];
    [_codeInfo setHidden:YES];
    [_codeLabel setUserInteractionEnabled:NO];
    [_percentageLabel setHidden:NO];
    [_porcetangeLabel setHidden:NO];
    [_logoImage setHidden:NO];
    _ticketImage.image = [UIImage imageNamed:@"ticket"];
}

- (void)copyCodeTap:(UITapGestureRecognizer *) sender {
    [_codeLabel becomeFirstResponder];
    UIMenuController * menu = [UIMenuController sharedMenuController];
    UIMenuItem * item1 = [[UIMenuItem alloc] initWithTitle:@"Copiar" action:@selector(onCustom1:)];
    menu.menuItems = @[item1];
    [menu setTargetRect:CGRectMake(_codeLabel.frame.size.width / 2, 0, 0, 0) inView:_codeLabel];
    [menu setMenuVisible:YES animated:YES];//display
}

- (void) onCustom1: (UIMenuController*) sender {
    if (!_codeLabel.text) return;
        UIPasteboard * paste = [UIPasteboard generalPasteboard];
        paste.string = _codeLabel.text;
}

//The View where the Menu is located must be implemented
- (BOOL)canBecomeFirstResponder {
    return YES;
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    if(action == @selector(onCustom1:)) {
        return YES;
    } else {
        return NO;
    }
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
                       [self dismissViewControllerAnimated:YES completion:nil];
                       [delegate expireSession];
                    }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSMutableArray *result = [responseDict objectForKey:@"Detalle"];
            
            BenefitsCupponVO *cuppon = [[BenefitsCupponVO alloc] init];
            if (result && ![result isKindOfClass:[NSNull class]] && result.count > 0) {
                cuppon = [Parser tryParseData:result[0] toObjectOfClass:[BenefitsCupponVO class]];
            }
            NSString *urlString = [NSString stringWithFormat:@"%@", cuppon.ruta];
            NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
            NSURL *url = [NSURL URLWithString:webStringURL];
            
            BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];

            if (imageInCache) {
                // La imagen está en la caché, cargarla desde allí
                [_cuponImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgLogoCoppelPublicidadPlaceholder"]];
                [_logoImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgLogoCoppelPublicidadPlaceholder"]];
                
            } else {
                [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
                     if (image) {
                         NSLog(@"finish... loading image %@",url.absoluteString);
                         [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                         [_cuponImage setImage:image];
                         [_logoImage setImage:image];
                       
                     } else {
                         NSLog(@"%@ : flowing-Url:- %@", error, urlString);
                     }
                }];
            }
            NSString *percentage;
            NSString *descuento;
            if ([cuppon.descuento containsString:@"%"]) {
                NSArray *components = [cuppon.descuento componentsSeparatedByString:@"%"];
                NSString *percentageString = components[0];
                percentage = [NSString stringWithFormat:@"%@%%", percentageString];
                descuento = components[1];
                _porcetangeLabel.text = [NSString stringWithFormat:@"%@%%", percentageString];
                _percentageLabel.text = [NSString stringWithFormat:@"%@", descuento];
                _descountPorcentageLabel.text = [NSString stringWithFormat:@"%@%%", percentageString];
                _descountLabel.text = [NSString stringWithFormat:@"%@", descuento];
            } else {
                _descountLabel.text = cuppon.descuento;
                _percentageLabel.text = cuppon.descuento;
            }
            
            UIFont *fontSizeMessage = _infoTextView.font;
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc]init] ;
            [paragraphStyle setAlignment:NSTextAlignmentLeft];
            NSString *body = [NSString stringWithFormat:@"%@\n\n%@", cuppon.nota, cuppon.requisitos];
            NSString *title = [NSString stringWithFormat:@"%@", cuppon.empresa];
            NSString *styleString= [body stringByAppendingString:[NSString stringWithFormat:@"<style>body{font-family: '%@'; font-size:%fpx;}</style>",fontSizeMessage.fontName, fontSizeMessage.pointSize]];
                    
            NSMutableAttributedString * attrStr = [[NSMutableAttributedString alloc] initWithData:[styleString dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
            [attrStr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, attrStr.length)];
            [attrStr addAttributes:@{NSForegroundColorAttributeName:[UIColor colorNamed:@"Labels"]} range:NSMakeRange(0, attrStr.length)];
            _infoTextView.attributedText = attrStr;
            
            
            NSString *address = cuppon.domicilio;
            NSString *phone = [NSString stringWithFormat:@"%@", cuppon.telefono];
            
            _infoTextView.text = [NSString stringWithFormat:@"%@\n\n%@\n\n%@\n\n%@", title,_infoTextView.text,address, phone];
            
            NSMutableAttributedString *atrrFinal = [[NSMutableAttributedString alloc] initWithString:_infoTextView.text];
            [atrrFinal addAttribute:NSFontAttributeName
                          value:[UIFont fontWithName:@"Circular-Bold" size:16]
                          range:NSMakeRange(0, title.length)];
            
            [atrrFinal addAttribute:NSFontAttributeName
                          value:[UIFont fontWithName:[NSString stringWithFormat:@"%@",_infoTextView.font.fontName] size:16]
                          range:NSMakeRange(title.length, _infoTextView.text.length - title.length)];
            
            [atrrFinal addAttributes:@{NSForegroundColorAttributeName:[UIColor colorNamed:@"Labels"]} range:NSMakeRange(0, _infoTextView.text.length)];
            _infoTextView.attributedText = atrrFinal;
            
            [self codeService:@"2" company:_idEmpresa idUser:[NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente]];
            [self showViewItems];
            
            [hud dismiss];
        }
    } errorBlock:^(id error) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)codeService:(NSString*)optionNumber company:(NSString *)companyID idUser:(NSString *)idUser {
    [BenefitsCodeWSFacade beneficiosCode:optionNumber company:companyID idUser:idUser successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            if ([errorCode isEqualToString:@"-6"]) {
                [self dismissViewControllerAnimated:YES completion:nil];
                [delegate expireSession];
             }
        } else {
            if ([optionNumber isEqualToString:@"2"]) {
                NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSMutableArray *result = [responseDict objectForKey:@"res"];
                BenefitsCodeVO *codeBenefit = [[BenefitsCodeVO alloc] init];
                if (result && ![result isKindOfClass:[NSNull class]] && result.count > 0) {
                    codeBenefit = [Parser tryParseData:result[0] toObjectOfClass:[BenefitsCodeVO class]];
                }
                if (codeBenefit.opcDescApp == 1) {
                    _codeOn = YES;
                }
            } else {
                [UIView transitionWithView:_ticketImage duration:1.0 options:UIViewAnimationOptionTransitionFlipFromTop animations:^ {
                    NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSMutableArray *result = [responseDict objectForKey:@"res"];
                    NSString *codeValue = @"";
                    if (result && ![result isKindOfClass:[NSNull class]] && result.count > 0) {
                        codeValue = [NSString stringWithFormat:@"%@", [result[0] valueForKey:@"des_codigo"]];
                    }
                    _codeButtonHeight.constant = 0;
                    [_codeButton setUserInteractionEnabled:NO];
                    [_codeButton setHidden:YES];
                    _publicityButtonBottomConstraint.constant = 24;
                    _codeLabel.text = codeValue;
                    [_percentageLabel setHidden:YES];
                    [_porcetangeLabel setHidden:YES];
                    [_logoImage setHidden:YES];
                    _ticketImage.image = [UIImage imageNamed:@"ticket-1"];
                                    
                    }
                    completion:^(BOOL finished){
                    [_codeLabel setHidden:NO];
                    [_codeInfo setHidden:NO];
                        ////NSLog(@"Animations completed.");
                        // do something…
                    }];
            }
            
            [hud dismiss];
        }
    } errorBlock:^(id error) {
        [hud dismiss];
    }];
}

-(void)adCompany:(NSString*)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude {
    [BenefitsMainWSFacade beneficiosMain:requestNumber state:stateNumber city:cityNumber service:keyService company:companyID search:searchText latitud:latitud longitude:longitude successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    [self dismissViewControllerAnimated:YES completion:nil];
                    [delegate expireSession];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:NO completion:nil];
        } else {
            NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSMutableArray *result = [responseDict objectForKey:@"Beneficios"] ?: [responseDict objectForKey:@"Publicidad"];
            //NSMutableArray *result = [responseDict objectForKey:@"Publicidad"];
            BenefitsAdCuppon *ad = [[BenefitsAdCuppon alloc] init];
            if (result && ![result isKindOfClass:[NSNull class]] && result.count > 0) {
                ad = [Parser tryParseData:result[0] toObjectOfClass:[BenefitsAdCuppon class]];
            }
            NSString *urlString = [NSString stringWithFormat:@"%@", ad.ruta];
            NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
            NSURL *url = [NSURL URLWithString:webStringURL];
            if (IS_IPHONE_X || IS_IPHONE_XR) {
//                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgCuponiPhoneX"]];
                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgCuponiPhoneX"] options:SDWebImageDelayPlaceholder & SDWebImageRefreshCached completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    if (error) {
                        [_scrollImage setScrollEnabled:NO];
                    } else {
                        [_scrollImage setUserInteractionEnabled:YES];
                    }
                }];
            } else if (IS_IPHONE_5) {
//                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgCuponiPhone5"]];
                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgCuponiPhone5"] options:SDWebImageDelayPlaceholder & SDWebImageRefreshCached completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    if (error) {
                        [_scrollImage setScrollEnabled:NO];
                    } else {
                        [_scrollImage setUserInteractionEnabled:YES];
                    }
                }];
            } else {
//                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgPublicidad"]];
                [_fullViewImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"imgPublicidad"] options:SDWebImageDelayPlaceholder & SDWebImageRefreshCached completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    if (error) {
                        [_scrollImage setScrollEnabled:NO];
                    } else {
                        [_scrollImage setUserInteractionEnabled:YES];
                    }
                }];
            }
            [hud dismiss];
            [UIView transitionWithView:_mainView duration:1.0 options:UIViewAnimationOptionTransitionFlipFromLeft animations:^ {
                [_infoView setHidden:YES];
                [_ticketCuponView setHidden:YES];
                [_lessInfoLabel setHidden:YES];
                [_fullViewImage setHidden:NO];
                [_adButton setHidden:YES];
                [_ticketCuponView setUserInteractionEnabled: NO];
                [_testScroll setUserInteractionEnabled:NO];
//                [_descuentoLabel setHidden:YES];
//                [_descriptionLabel setHidden:YES];
//                [_masInfomacionLabel setHidden:YES];
//                [_adButton setUserInteractionEnabled:YES];
//                [_closeButton setImage:[UIImage imageNamed:@"icnExitShadow"] forState: UIControlStateNormal];
                                
                }
                completion:^(BOOL finished){
                    if (finished) {
                                    
                    }
                    ////NSLog(@"Animations completed.");
                    // do something…
                }];
        }
    } errorBlock:^(id error) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                   [self backNavigation];
               } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.fullViewImage;
}

- (void)textViewDidChangeSelection:(UITextView *)textView {
    if(!NSEqualRanges(textView.selectedRange, NSMakeRange(0, 0))) {
        textView.selectedRange = NSMakeRange(0, 0);
    }
}

-(void)backNavigation {
    [self dismissViewControllerAnimated:YES completion:nil];
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)hideViewItems {
//    [_percentageLabel setHidden:YES];
//    [_descuentoLabel setHidden:YES];
//    [_noteLabel setHidden:YES];
//    [_descriptionLabel setHidden:YES];
//    [_masInfomacionLabel setHidden:YES];
//    [_logoImage setHidden:YES];
//    [_adButton setHidden:YES];
//    [_addressTextView setHidden:YES];
}

-(void)showViewItems {
//    [_percentageLabel setHidden:NO];
//    [_descuentoLabel setHidden:NO];
//    [_noteLabel setHidden:NO];
//    [_descriptionLabel setHidden:NO];
//    [_masInfomacionLabel setHidden:NO];
//    [_logoImage setHidden:NO];
//    [_adButton setHidden:NO];
//    [_addressTextView setHidden:NO];
}
@end

//
//  AlertViewController.m
//  KokoTemplate
//
//  Created by Christian on 29/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "AlertViewController.h"

@interface AlertViewController ()

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topToImage;           //8
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *imageHeight;          //76
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *imageWidth;           //76
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *imageTolblTitle;      //29
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblMessageHeight;     //73
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btnOkHeight;          //36
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btnOkTobtnCancel;     //19
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btnCancelHeight;      //36
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btnCancelToDown;      //11
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *seccondBtnHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *seccondBtnToDown;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *seccondBtnOkTobtnCancel;

@end

@implementation AlertViewController
@synthesize okButton;
@synthesize cancelButton;
@synthesize lblTitle;
@synthesize lblMessage;
@synthesize btnAccept;
@synthesize btnCancel;
@synthesize secondBtnAccept;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self setStyles];
//    _btnOkHeight.constant = 0;
//    _btnOkTobtnCancel.constant = 0;
//    _seccondBtnOkTobtnCancel.constant = 0;
    _seccondBtnToDown.constant = 35;
    _btnCancelToDown.constant = 35;
    if(_askPermissions)
    {
        [self imageHidden];
        [self buttonCancelHidden];
        [lblTitle setText:@"Alerta"];
        [lblMessage setText:@"Usted no tienes los permisos para ejecutar esta acción"];
    }
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // Para este punto Alerts.m ya colocó el texto en lblMessage; recalculamos su alto.
    [self adjustMessageHeightIfNeeded];
}

-(void)adjustMessageHeightIfNeeded {
    NSString *msg = lblMessage.text ?: @"";
    if (msg.length == 0 || self.lblMessageHeightCheck == nil) return;
    // Forzamos layout para obtener el ancho real del label (varía por tamaño de pantalla).
    [self.view layoutIfNeeded];
    CGFloat width = lblMessage.bounds.size.width;
    if (width <= 0) width = 192;
    UIFont *font = lblMessage.font ?: [UIFont systemFontOfSize:15];
    CGSize size = [msg boundingRectWithSize:CGSizeMake(width, CGFLOAT_MAX)
                                    options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                 attributes:@{NSFontAttributeName: font}
                                    context:nil].size;
    CGFloat needed = ceilf(size.height) + 4;
    CGFloat current = self.lblMessageHeightCheck.constant;
    if (needed > current) {
        CGFloat delta = needed - current;
        self.lblMessageHeightCheck.constant = needed;
        _alertViewHeight.constant += delta;
        [self.view layoutIfNeeded];
    }
}

-(void)setStyles
{
    //[_alertView setBackgroundColor:[Colors coppelBlueAlertBackground]];
    
    if (_newStyle) {
       // [Styles setLabelTitleAlertNew:lblTitle];
        //[Styles setLabelMessageAlertNew:lblMessage];
    } else {
        //[Styles setLabelTitleAlert:lblTitle];
        [Styles setLabelMessageAlert:lblMessage];
        [lblMessage setFont:[Fonts mainTitleFont]];
    }
    
    [Styles setBorderForView:_alertView];
    [Styles setBorderForView:btnAccept];
    [Styles setBorderForView:btnCancel];
    
   // [btnAccept setTitleColor:[Colors coppelBlueBackground] forState:UIControlStateNormal];
    //[btnCancel setTitleColor:[Colors coppelBlueBackground] forState:UIControlStateNormal];
    //[secondBtnAccept setTitleColor:[Colors coppelBlueBackground] forState:UIControlStateNormal];
    
    //[btnAccept setBackgroundColor:[UIColor whiteColor]];
    //[btnCancel setBackgroundColor:[UIColor whiteColor]];
    //[secondBtnAccept setBackgroundColor:[UIColor whiteColor]];
}

- (IBAction)okButtonPressed:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(okButton != nil)
        okButton();
}

- (IBAction)okSecondButtonPressed:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(okButton != nil)
        okButton();
}


- (IBAction)cancelButtonPressed:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(cancelButton != nil)
        cancelButton();
}

-(void) setAcceptBlock:(Baseblock)block{
    okButton = block;
}

-(void) setCancelBlock:(Baseblock)block{
    cancelButton = block;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void) imageHidden{
    _alertViewHeight.constant = _alertViewHeight.constant - (_topToImage.constant + _imageHeight.constant) + 15;
    _imageHeight.constant = 0.0;
    _topToImage.constant = 0.0;
}

-(void) titleHidden{
    _alertViewHeight.constant = 240;
    _lblTitleHeight.constant = 0;
    lblTitle.frame = CGRectMake(17, 109, 192, 0);
    ////NSLog(@"%@", NSStringFromCGRect(lblTitle.frame));
    _lblTitleTolblMessage.constant = 0;
}

-(void) messageHidden{
    _alertViewHeight.constant = _alertViewHeight.constant - (_lblMessageHeight.constant + _lblMessageTobtnOk.constant);
    _lblMessageHeight.constant = 0;
    _lblMessageTobtnOk.constant = 0;
}

-(void) buttonCancelHidden{
    [btnAccept setUserInteractionEnabled:YES];
    [btnAccept setHidden:NO];
    _alertViewHeight.constant = _alertViewHeight.constant - (_btnCancelHeight.constant + _btnOkTobtnCancel.constant);
    _btnCancelHeight.constant = 0;
    _btnOkTobtnCancel.constant = 0;
    _seccondBtnHeight.constant = 0;
    _seccondBtnOkTobtnCancel.constant = 0;
    _seccondBtnToDown.constant = 11;
    _btnCancelToDown.constant = 11;
    [secondBtnAccept setUserInteractionEnabled:NO];
    [secondBtnAccept setHidden:YES];
}

-(void) correctSizeFromTwoButton {
    _btnOkHeight.constant = 0;
    
}

-(void) restartView {
    [self.view setNeedsDisplay];
}

-(void) sendDownloadImage {
    _topToImage.constant = 30;
    _imageHeight.constant = 120;
    _imageWidth.constant = 120;
}

-(void) letterSendDownloadImage {
    _alertViewHeight.constant = 320;
    _topToImage.constant = 20;
    _imageHeight.constant = 120;
    _imageWidth.constant = 120;
}

-(void) messageFull {
    _alertViewHeight.constant = 320;
    _lblTitleHeight.constant = 0;
    _lblTitleTolblMessage.constant = 0;
    _lblMessageTobtnOk.constant = 30;
    _lblTitleHeight.constant = 0;
    lblTitle.frame = CGRectMake(17, 109, 192, 0);
    ////NSLog(@"%@", NSStringFromCGRect(lblTitle.frame));
    _lblTitleTolblMessage.constant = 0;
}

@end

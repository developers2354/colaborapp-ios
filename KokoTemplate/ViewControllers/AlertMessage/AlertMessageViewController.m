//
//  AlertMessageViewController.m
//  KokoTemplate
//
//  Created by Christian on 08/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "AlertMessageViewController.h"

@interface AlertMessageViewController (){
    int defaultImageHeight;
    int defaultButtonHeight;
}
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btnMainActionHeightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *imgMainHeightConstraint;
@property (weak, nonatomic) IBOutlet UIView *backGroundView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topToImageTitlelbConstraint;
@property (weak, nonatomic) IBOutlet UIButton *closeButon;

@end

@implementation AlertMessageViewController
@synthesize actionBlock = _actionBlock;
@synthesize lblDescription = _lblDescription;
@synthesize btnClose = _btnClose;
@synthesize btnMainAction = _btnMainAction;
@synthesize imgMain = _imgMain;
@synthesize lblTitle = _lblTitle;
@synthesize urlString = _urlString;

- (void)viewDidLoad {
    [super viewDidLoad];
    defaultImageHeight = 330;
    defaultButtonHeight = 40;
    [Styles setBorderAndShadow:_backGroundView];
    // Do any additional setup after loading the view from its nib.
    [self setStyles];
}

-(void) setStyles{
    [_lblTitle setFont:[Fonts mainTitleFont]];
    [_lblDescription setFont:[Fonts mainTitleFont]];
    
    [_btnMainAction setBackgroundGradientColor:[UIColor darkGrayColor] and:[UIColor darkGrayColor]];
    [_lblDescription setFont:[Fonts mainTitleFont]];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)hideActionButton:(BOOL)hide{
    [_btnMainAction setHidden:hide];
    if(hide)
        _btnMainActionHeightConstraint.constant = 0;
    else
        _btnMainActionHeightConstraint.constant = defaultButtonHeight;
}

-(void)setMainButtonTitle:(NSString *)text{
    [_btnMainAction setTitle:text forState:UIControlStateNormal];
}

-(void)hideDescriptionLabel:(BOOL)hide{
    [_lblDescription setHidden:hide];
}

-(void)setImageFullscreen:(BOOL)hide{
    [_imgMain setHidden:hide];
    if(hide)
        _imgMainHeightConstraint.constant = 0;
    else
        _topToImageTitlelbConstraint.constant = 341;
        _imgMainHeightConstraint.constant = defaultButtonHeight;
}

-(void)showImage:(NSString*)image{
    if ([image isEqualToString:@""]) {
        [_imgMain setHidden:YES];
        _imgMainHeightConstraint.constant = 0;
        ////NSLog(@"frame");
    } else {
        if (IS_IPHONE_5) {
            [_imgMain setHidden:YES];
            _imgMainHeightConstraint.constant = 0;
        } else {
            [_imgMain setHidden:NO];
        }
    }
}

- (IBAction)mainAction:(id)sender {
    if(_actionBlock != nil)
        _actionBlock();
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void) setAlertAction:(NSString*)action{
    _urlString = action;
}

-(void)hideCloseButton:(NSString*) value{
    if([value isEqualToString:@"1"]){
        [_btnClose setHidden:YES];
        [_closeButon setHidden:YES];
        [_btnMainAction setHidden:YES];
    }
    else{
        [_btnClose setHidden:NO];
        [_closeButon setHidden:NO];
        [_btnMainAction setHidden:NO];
    }
    
}

-(void)setTitleText:(NSString*)title{
    [_lblTitle setText:title];
}

-(void)setCompletioningHandler:(Baseblock)completion{
    _actionBlock = completion;
}

- (IBAction)closeAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

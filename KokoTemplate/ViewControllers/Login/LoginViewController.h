//
//  LoginViewController.h
//  KokoTemplate
//
//  Created by Erick on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UITextForm.h"
#import "AppDelegate.h"


@interface LoginViewController : UIViewController<TextFieldFormDelegate, PushNavigationDelegate>
//@property (strong, nonatomic) RecaptchaClient *recaptchaClient;
@property (strong, nonatomic) UserVM *vmUser;
@property (weak, nonatomic) IBOutlet UIImageView *icono_gafeteV2;

@property (strong, nonatomic) UITapGestureRecognizer *gafeteTapper;
@property (weak, nonatomic, readonly) IBOutlet UIButton *loginButton;
- (void)bloquearBoton:(id)sender;
@property (assign, nonatomic) BOOL iniciarDesactivado;
@property (weak, nonatomic) IBOutlet UILabel *mensajeOffline;

@end

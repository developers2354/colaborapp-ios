//
//  AlertWithTextFieldViewControllerViewController.m
//  KokoTemplate
//
//  Created by Sergio on 8/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "AlertWithTextFieldViewControllerViewController.h"
#import "Alerts.h"

@interface AlertWithTextFieldViewControllerViewController ()

@end

@implementation AlertWithTextFieldViewControllerViewController
@synthesize okButton;
@synthesize alertView;
@synthesize alertTitleLabel;
@synthesize alertMessageLabel;
@synthesize alertMailTextField;
@synthesize alertAceptButton;
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setStyles];
    self.errorLabel.hidden = YES;
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)setStyles {
    [Styles setBorderForView:alertAceptButton];
   // [alertAceptButton setTitleColor:[Colors coppelBlueBackground] forState:UIControlStateNormal];
    alertView.layer.cornerRadius = 5;
    //alertAceptButton.backgroundColor = [UIColor whiteColor];
    [alertMailTextField setTextFieldType:FormTypeEmail];
    [alertMailTextField setTextColor:[UIColor whiteColor]];
    if (SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(@"13.0")) {
        Ivar ivar =  class_getInstanceVariable([UITextField class], "_placeholderLabel.textColor");
        UILabel *placeholderLabel = object_getIvar(alertMailTextField, ivar);
        placeholderLabel.textColor = [UIColor whiteColor];
    } else {
        [alertMailTextField setValue:[UIColor whiteColor] forKeyPath:@"_placeholderLabel.textColor"];
    }
    
    alertMailTextField.returnKeyType = UIReturnKeyDone;
    alertMailTextField.text =   [NSString stringWithFormat:@"%@",[SimplePersistance GetUserInfo].email];
    
}


-(void) setAcceptBlock:(Baseblock)block{
    okButton = block;
}

- (IBAction)okAction:(id)sender {
    self.errorLabel.hidden = YES; // Ocultar el error al intentar de nuevo
    
    if (![self emptyValidation]) {
        // La validación falló, el errorLabel ya se mostró en emptyValidation
    } else {
        [delegate getMail:alertMailTextField.text];
        [self dismissViewControllerAnimated:YES completion:nil];
        if(okButton != nil)
            okButton();
    }
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Empty Validation
-(BOOL) emptyValidation{
    NSString *email = [alertMailTextField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    
    if (email.length == 0) {
        self.errorLabel.text = @"Por favor ingresa tu correo.";
        self.errorLabel.hidden = NO;
        [alertMailTextField becomeFirstResponder];
        return NO;
    }
    
    NSString *emailRegex = @"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    
    if (![emailTest evaluateWithObject:email]) {
        self.errorLabel.text = @"Por favor ingresa un correo válido.";
        self.errorLabel.hidden = NO;
        [alertMailTextField becomeFirstResponder];
        return NO;
    }
    
    return YES;
}



@end

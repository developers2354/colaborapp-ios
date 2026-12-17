//
//  InformationModalCalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "InformationModalCalculatorViewController.h"

@interface InformationModalCalculatorViewController ()
@property (weak, nonatomic) IBOutlet UIView *mainContentView;
@property (weak, nonatomic) IBOutlet UITextView *weekendsTextView;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIView *tilteView;
@property (weak, nonatomic) IBOutlet UIView *secondView;
@property (weak, nonatomic) IBOutlet UIView *seconTitleContenteView;
@property (weak, nonatomic) IBOutlet UIButton *secondOkButton;
@property (weak, nonatomic) IBOutlet UIButton *knowMoreButton;

@end

@implementation InformationModalCalculatorViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    if (_checkOn != YES) {
        _mainContentView.layer.cornerRadius = 5;
        _okButton.layer.cornerRadius = 5;
        _tilteView.layer.cornerRadius = 5;

        UIColor *labelsColor = [UIColor colorNamed:@"Labels"];
        UIColor *blueTextColor = [UIColor colorNamed:@"Hyperlinks_Calculadora"];
        UIColor *highlightsColor = [UIColor colorNamed:@"Highlights_DarkMode"];

        _weekendsTextView.linkTextAttributes = @{
            NSForegroundColorAttributeName: blueTextColor,
            NSUnderlineStyleAttributeName: @(NSUnderlineStyleSingle)
        };
        _weekendsTextView.tintColor = blueTextColor;

        NSMutableAttributedString *aStr = [_weekendsTextView.attributedText mutableCopy];
        [aStr addAttribute:NSForegroundColorAttributeName value:labelsColor range:NSMakeRange(0, aStr.length)];

        NSRange linkRange = [aStr.string rangeOfString:@"aquí"];
        if (linkRange.location != NSNotFound) {
            [aStr addAttribute:NSLinkAttributeName value:@"https://serviciosdigitales.imss.gob.mx/semanascotizadas-web/usuarios/IngresoAsegurado" range:linkRange];
        }

        NSString *curp = [SimplePersistance GetUserInfo].Curp ?: @"";
        NSRange curpPlaceholderRange = [aStr.string rangeOfString:@"CESM8908MDF02RS"];
        if (curpPlaceholderRange.location != NSNotFound && curp.length > 0) {
            [aStr replaceCharactersInRange:curpPlaceholderRange withString:curp];
        }
        NSRange curpRange = [aStr.string rangeOfString:curp];
        if (curpRange.location != NSNotFound) {
            [aStr addAttribute:NSForegroundColorAttributeName value:highlightsColor range:curpRange];
        }

        NSString *nss = [SimplePersistance GetUserInfo].Nss ?: @"";
        NSRange nssPlaceholderRange = [aStr.string rangeOfString:@"RCSCM2KM08D"];
        if (nssPlaceholderRange.location != NSNotFound && nss.length > 0) {
            [aStr replaceCharactersInRange:nssPlaceholderRange withString:nss];
        }
        NSRange nssRange = [aStr.string rangeOfString:nss];
        if (nssRange.location != NSNotFound) {
            [aStr addAttribute:NSForegroundColorAttributeName value:highlightsColor range:nssRange];
        }

        NSString *name = [SimplePersistance GetUserInfo].nombre ?: @"";
        NSRange namePlaceholderRange = [aStr.string rangeOfString:@"[Nombre persona]"];
        if (namePlaceholderRange.location != NSNotFound && name.length > 0) {
            [aStr replaceCharactersInRange:namePlaceholderRange withString:name];
        }
        NSRange nameRange = [aStr.string rangeOfString:name];
        if (nameRange.location != NSNotFound) {
            [aStr addAttribute:NSForegroundColorAttributeName value:labelsColor range:nameRange];
        }

        [_weekendsTextView setAttributedText:aStr];
    } else {
        [_mainContentView setHidden:YES];
        [_secondView setHidden:NO];
        _seconTitleContenteView.layer.cornerRadius = 3;
        _secondView.layer.cornerRadius = 5;
        _secondOkButton.layer.cornerRadius = 5;
    }
    [self knowMoreButtonUISetup];
    
}

#pragma mark UI

-(void)knowMoreButtonUISetup {
    NSString *title = @"Conoce más al respecto";
    NSDictionary *attrs = @{
        NSForegroundColorAttributeName: [UIColor colorNamed:@"Hyperlinks_Calculadora"],
        NSUnderlineStyleAttributeName: @(NSUnderlineStyleSingle)
    };

    NSAttributedString *attributedTitle =
        [[NSAttributedString alloc] initWithString:title attributes:attrs];

    [self.knowMoreButton setAttributedTitle:attributedTitle forState:UIControlStateNormal];
}

#pragma mark IBAction

- (IBAction)okButtonAction:(id)sender {
    [delegate closeModal];
}

- (IBAction)secondOKAction:(id)sender {
    [delegate closeModal];
}

- (IBAction)moreInformationAction:(id)sender {
    MoreInfoViewController *navigation = [[MoreInfoViewController alloc]initWithNibName:@"MoreInfoViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (void)closeModal {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

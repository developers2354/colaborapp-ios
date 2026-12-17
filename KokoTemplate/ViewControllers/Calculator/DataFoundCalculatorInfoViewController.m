//
//  DataFoundCalculatorInfoViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "DataFoundCalculatorInfoViewController.h"

@interface DataFoundCalculatorInfoViewController ()
@property (weak, nonatomic) IBOutlet UITextView *infoTextview;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *heightViewConstraint;
@property (weak, nonatomic) IBOutlet UIView *mainContentView;
@property (weak, nonatomic) IBOutlet UIView *titleContentView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightArrowToTileConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightImageHeightConstraint;

@end

@implementation DataFoundCalculatorInfoViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];

    UIColor *labelsColor = [UIColor colorNamed:@"Labels"];
    UIColor *highlightColor = [UIColor colorNamed:@"Highlights_DarkMode"];

    NSMutableAttributedString *aStr = [_infoTextview.attributedText mutableCopy];
    [aStr addAttribute:NSForegroundColorAttributeName value:labelsColor range:NSMakeRange(0, aStr.length)];

    NSRange linkRange = [aStr.string rangeOfString:@"aquí"];
    if (linkRange.location != NSNotFound) {
        [aStr addAttribute:NSLinkAttributeName value:@"https://serviciosdigitales.imss.gob.mx/semanascotizadas-web/usuarios/IngresoAsegurado" range:linkRange];
        [aStr addAttribute:NSForegroundColorAttributeName value:[UIColor colorNamed:@"Labels_primary_blue_white"] range:linkRange];
    }

    NSString *curp = [SimplePersistance GetUserInfo].Curp ?: @"";
    NSRange curpPlaceholderRange = [aStr.string rangeOfString:@"CESM8908MDF02RS"];
    if (curpPlaceholderRange.location != NSNotFound && curp.length > 0) {
        [aStr replaceCharactersInRange:curpPlaceholderRange withString:curp];
    }
    NSRange curpRange = [aStr.string rangeOfString:curp];
    if (curpRange.location != NSNotFound) {
        [aStr addAttribute:NSForegroundColorAttributeName value:highlightColor range:curpRange];
    }

    NSString *nss = [SimplePersistance GetUserInfo].Nss ?: @"";
    NSRange nssPlaceholderRange = [aStr.string rangeOfString:@"CESM8908RCC64"];
    if (nssPlaceholderRange.location != NSNotFound && nss.length > 0) {
        [aStr replaceCharactersInRange:nssPlaceholderRange withString:nss];
    }
    NSRange nssRange = [aStr.string rangeOfString:nss];
    if (nssRange.location != NSNotFound) {
        [aStr addAttribute:NSForegroundColorAttributeName value:highlightColor range:nssRange];
    }

    NSString *name = [SimplePersistance GetUserInfo].nombre ?: @"";
    NSRange namePlaceholderRange = [aStr.string rangeOfString:@"[Nombre persona]"];
    if (namePlaceholderRange.location != NSNotFound && name.length > 0) {
        [aStr replaceCharactersInRange:namePlaceholderRange withString:name];
    }

    [_infoTextview setAttributedText:aStr];
    [self configModal:_option];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _mainContentView.layer.cornerRadius = 6;
    _titleContentView.layer.cornerRadius = 6;
}

#pragma mark - IBAction

- (IBAction)closeButtonAction:(id)sender {
    [delegate closeModal];
}

-(void)configModal:(int)option {
    [_titleInfoLabel setHidden:NO];
    switch (option) {
        case 1:
            _infoLabel.text = @"Localiza dentro de tu Estado de cuenta tu saldo Afore.";
            _titleInfoLabel.text = @"Saldo Afore";
            [_leftImageArrow setHidden:YES];
            [_rightImageArrow setHidden:YES];
            _mainInfoImage.image = [UIImage imageNamed:@"reporteIMSS-SaldoAFORE"];
            [_infoTextview setHidden:YES];
            _heightViewConstraint.constant = 488;
            [_titleInfoLabel setHidden:YES];
            break;
        case 2:
            _infoLabel.text = @"Localiza dentro de tu Estado de cuenta tu saldo de ahorro voluntario Afore.";
            _titleInfoLabel.text = @"Saldo de ahorro voluntario Afore";
            [_leftImageArrow setHidden:YES];
            [_rightImageArrow setHidden:NO];
            _rightArrowToTileConstraint.constant = -25;
            _rightImageArrow.image = [UIImage imageNamed:@"Group 69328"];
            _mainInfoImage.image = [UIImage imageNamed:@"reporte IMSS1"];
            [_infoTextview setHidden:YES];
            _heightViewConstraint.constant = 450;
            break;
        case 3:
            _infoLabel.text = @"Localiza dentro de tu Estado de cuenta tu saldo Infonavit.";
            _titleInfoLabel.text = @"Saldo Infonavit";
            [_leftImageArrow setHidden:YES];
            [_rightImageArrow setHidden:NO];
//            _rightArrowToTileConstraint.constant = -25;
            _rightImageArrow.image = [UIImage imageNamed:@"Group 69329"];
            _mainInfoImage.image = [UIImage imageNamed:@"reporte IMSS"];
            [_infoTextview setHidden:YES];
            _heightViewConstraint.constant = 494;
            _rightImageHeightConstraint.constant = 182;
            _rightImageArrow.contentMode = UIViewContentModeScaleToFill;
            break;
    }
}

@end

//
//  Alerts.m
//  KokoTemplate
//
//  Created by Uriel on 27/02/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "Alerts.h"

@implementation Alerts
+(AlertViewController*)alertForInactiveModule:(int)module {
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [alert restartView];
    [alert imageHidden];
    [alert buttonCancelHidden];
    [alert setOkButton:nil];
    alert.lblTitle.text = @"Atención";
    NSString *checkMessage = @"";
    switch (module) {
        case 0:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_PROFILE"]];
            break;
        case 1:
        default:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_SAVINGS"]];
            break;
        case 2:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_PAYSHEET"]];
            break;
        case 3:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_CARTASCONFIG"]];
            break;
        case 4:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_BENEFICIOS"]];
            break;
        case 5:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_TRAVEL_EXPENSES"]];
            break;
        case 6:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_HOLIDAYS"]];
            break;
        case 7:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_VISIONARIOS"]];
            break;
        case 8:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COMUNICADOS"]];
            break;
        case 9:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_ENCUESTAS"]];
            break;
        case 10:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COLLAGE"]];
            break;
        case 11:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_QR"]];
            break;
        case 12:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_STAYHOME"]];
            break;
        case 13:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COVID_SURVEY"]];
            break;
        case 14:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VACANT_MESSAGE"]];
            break;
        case 15:
            checkMessage = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COVID_SURVEY"]];
            break;
        
    }
    if (checkMessage != nil) {
           alert.lblMessage.text = checkMessage;
    } else {
        checkMessage = @"El módulo perfil no se encuentra activo";
    }
    
    return alert;
}

+(AlertViewController*) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel errorCode:(NSString*)errorCode whitFontSize:(int)fontSize {
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    [alert setAcceptBlock:accept];
    [alert setCancelBlock:cancel];
    [alert restartView];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [alert imageHidden];
    if(!btnCancel)
        [alert buttonCancelHidden];
    if (fontSize != 0) {
        UIFont *fontSizeMessage = alert.lblMessage.font;
        alert.lblMessage.font = [fontSizeMessage fontWithSize:fontSize];
    }
    if (errorCode != nil) {
        NSNumber *numberErrorCode = [[NSNumber alloc]initWithInteger:[errorCode integerValue]];
        switch ([numberErrorCode intValue]) {
            case -6:
                alert.lblTitle.text = @"Alerta";
                alert.lblMessage.text = @"La sesión ha expirado";
                break;
                
            case -10:
                //"Code -10"
                alert.lblTitle.text = title;
                alert.lblMessage.text = message;
                break;
                
            case -11:
                //Code - 11"
                alert.lblTitle.text = title;
                alert.lblMessage.text = message;
                break;
                
            case -13:
                alert.lblTitle.text = @"Atención";
                alert.lblMessage.text = @"Error, por favor verifica tu conexión a internet";
                break;
            
            default:
                //"Code default"
                alert.lblTitle.text = @"Alerta";
                alert.lblMessage.text = @"Servicio no disponible en este momento, intente más tarde";
                break;
        }
    }else {
        alert.lblTitle.text = title;
        alert.lblMessage.text = message;
    }
   
    [alert.btnAccept setTitle:titleBtn forState:UIControlStateNormal];
    return alert;
}

+(AlertViewController*) alertToCloseSessionOrCancelHolidays:(NSString *)title andMessage:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel itsCancelAction:(BOOL)cancelAction {
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [alert setAcceptBlock:accept];
    [alert setCancelBlock:cancel];
    [alert restartView];
    [alert imageHidden];
    if (cancelAction) {
        alert.lblMessageTobtnOk.constant = 0;
        [alert correctSizeFromTwoButton];
        [alert.btnCancel setTitle:@"No" forState:UIControlStateNormal];
        [alert.secondBtnAccept setTitle:@"Sí" forState:UIControlStateNormal];
    }else{
        [alert.secondBtnAccept setTitle:@"Salir" forState:UIControlStateNormal];
        [alert.btnCancel setTitle:@"Regresar" forState:UIControlStateNormal];
        alert.lblMessageTobtnOk.constant = -30;
    }
    alert.lblTitle.text = title;
    alert.lblMessage.text = message;
    return alert;
}
@end

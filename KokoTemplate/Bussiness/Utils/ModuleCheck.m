//
//  ModuleCheck.m
//  KokoTemplate
//
//  Created by Sergio on 14/09/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "ModuleCheck.h"

@implementation ModuleCheck

+(BOOL)checkModuleActive:(int)module {
    
    NSString *checkModule;
    
    switch (module) {
        case 0:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_WITHDRAW"]];
            break;
        case 1:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_PAY"]];
            break;
        case 2:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_ADDITIONALS"]];
            break;
        case 3:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_PROOF"]];
            break;
        case 4:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_VISA"]];
            break;
        case 5:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_CREDIT"]];
            break;
        case 6:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_INFONAVIT"]];
            break;
        case 7:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_IMSS"]];
            break;
        case 8:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_KINDER"]];
            break;
        case 9:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_PAYROLL"]];
            break;
        case 10:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_BONUS"]];
            break;
        case 11:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_GAS"]];
            break;
        case 12:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_PTU"]];
            break;
        case 13:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_ALLOWANCE"]];
            break;
        case 14:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_FUND"]];
            break;
        case 15:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_MANAGER_AUTHORIZE"]];
            break;
        case 16:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_MANAGER_CONTROLS"]];
            break;
        case 17:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_REQUEST"]];
            break;
        case 18:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_CALENDAR"]];
            break;
        case 19:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL"]];
            break;
        case 20:
            checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MYMOVEMENTS"]];
            break;
        default:
            break;
    }
    
    if ([checkModule containsString:@"YES"]) {
        return YES;
    } else {
        return NO;
    }
    return  NO;
}

+(NSString*)getMessageBlock:(int)module {
    NSString *message;
    switch (module) {
        case 0:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_WITHDRAW_MESSAGE"]];
            break;
        case 1:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_PAY_MESSAGE"]];
            break;
        case 2:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_FUND_ADDITIONALS_MESSAGE"]];
            break;
        case 3:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_PROOF_MEESAGE"]];
            break;
        case 4:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_VISA_MEESAGE"]];
            break;
        case 5:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_CREDIT_MESSAGE"]];
            break;
        case 6:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_INFONAVIT_MESSAGE"]];
            break;
        case 7:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_IMSS_MESSAGE"]];
            break;
        case 8:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LETTER_KINDER_MESSAGE"]];
            break;
        case 9:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_PAYROLL_MESSAGE"]];
            break;
        case 10:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_BONUS_MESSAGE"]];
            break;
        case 11:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_GAS_MESSAGE"]];
            break;
        case 12:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_PTU_MESSAGE"]];
            break;
        case 13:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_ALLOWANCE_MESSAGE"]];
            break;
        case 14:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VOUCHER_FUND_MESSAGE"]];
            break;
        case 15:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE"]];
            break;
        case 16:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE"]];
            break;
        case 17:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE"]];
            break;
        case 18:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE"]];
            break;
        case 19:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE"]];
            break;
        case 20:
            message = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MYMOVEMENTS_MESSAGE"]];
            break;
        default:
            break;
    }
    
    return message;
}

@end

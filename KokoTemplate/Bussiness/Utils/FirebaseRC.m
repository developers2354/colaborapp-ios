//
//  FirebaseRC.m
//  KokoTemplate
//
//  Created by Sergio on 3/6/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "FirebaseRC.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation FirebaseRC

-(void)remoteConfigCall:(void (^)(NSError *))onCompleteBLock {
    self.remoteConfig = [FIRRemoteConfig remoteConfig];

    [self.remoteConfig setDefaultsFromPlistFileName:@"RemoteConfigDefaults"];
    [self.remoteConfig fetchWithExpirationDuration:0 completionHandler:^(FIRRemoteConfigFetchStatus status, NSError * _Nullable error) {
        if (status == FIRRemoteConfigFetchStatusSuccess) {
            ////NSLog(@"Config fetched!");
            ///
            [self.remoteConfig activateWithCompletion:^(BOOL changed, NSError * _Nullable error){
                regionCode= self.remoteConfig[@"regionCode"].stringValue;
                URL_MAIN= self.remoteConfig[@"URL_MAIN"].stringValue;
                URL_MAINV2= self.remoteConfig[@"URL_MAINV2"].stringValue;
                ENDPOINT_LOGIN= self.remoteConfig[@"ENDPOINT_LOGIN"].stringValue;
                ENDPOINT_PROFILE= self.remoteConfig[@"ENDPOINT_PROFILE"].stringValue;
                ENDPOINT_SAVINGS= self.remoteConfig[@"ENDPOINT_SAVINGS"].stringValue;
                ENDPOINT_PAYSHEET= self.remoteConfig[@"ENDPOINT_PAYSHEET"].stringValue;
                ENDPOINT_CARTASCONFIG= self.remoteConfig[@"ENDPOINT_CARTASCONFIG"].stringValue;
                ENDPOINT_CARTASGENERAR= self.remoteConfig[@"ENDPOINT_CARTASGENERAR"].stringValue;
                ENDPOINT_PREVIEW= self.remoteConfig[@"ENDPOINT_PREVIEW"].stringValue;
                ENDPOINT_VALIDARFIRMA= self.remoteConfig[@"ENDPOINT_VALIDARFIRMA"].stringValue;
                ENDPOINT_BENEFICIOS= self.remoteConfig[@"ENDPOINT_BENEFICIOS"].stringValue;
                ENDPOINT_WITHDRAWSAVINGS= self.remoteConfig[@"ENDPOINT_WITHDRAWSAVINGS"].stringValue;
                ENDPOINT_TRAVEL_EXPENSES= self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES"].stringValue;
                ENDPOINT_TRAVEL_EXPENSES_COLABORATOR= self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES_COLABORATOR"].stringValue;
                ENDPOINT_TRAVEL_EXPENSES_GTE= self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES_GTE"].stringValue;
                ENDPOINT_INE= self.remoteConfig[@"ENDPOINT_INE"].stringValue;
                BLOCK_SAVINGS= self.remoteConfig[@"BLOCK_SAVINGS"].stringValue;
                BLOCK_PAYSHEET= self.remoteConfig[@"BLOCK_PAYSHEET"].stringValue;
                BLOCK_CARTASCONFIG= self.remoteConfig[@"BLOCK_CARTASCONFIG"].stringValue;
                BLOCK_BENEFICIOS= self.remoteConfig[@"BLOCK_BENEFICIOS"].stringValue;
                BLOCK_TRAVEL_EXPENSES= self.remoteConfig[@"BLOCK_TRAVEL_EXPENSES"].stringValue;
                BLOCK_HOLIDAYS= self.remoteConfig[@"BLOCK_HOLIDAYS"].stringValue;
                BLOCK_PROFILE= self.remoteConfig[@"BLOCK_PROFILE"].stringValue;
                BLOCK_VISIONARIOS= self.remoteConfig[@"BLOCK_VISIONARIOS"].stringValue;
                BLOCK_COMUNICADOS= self.remoteConfig[@"BLOCK_COMUNICADOS"].stringValue;
                BLOCK_ENCUESTAS= self.remoteConfig[@"BLOCK_ENCUESTAS"].stringValue;
                BLOCK_HUELLASAD= self.remoteConfig[@"BLOCK_HUELLASAD"].stringValue;
                MESSAGE_FOR_BLOCK= self.remoteConfig[@"MESSAGE_FOR_BLOCK"].stringValue;
                ENDPOINT_COLLAGE= self.remoteConfig[@"ENDPOINT_COLLAGE"].stringValue;
                BLOCK_COLLAGE= self.remoteConfig[@"BLOCK_COLLAGE"].stringValue;
                //ENDPOINT_HOME= self.remoteConfig[@"ENDPOINT_HOME"].stringValue;
                ENDPOINT_COMUNICADOS= self.remoteConfig[@"ENDPOINT_COMUNICADOS"].stringValue;
                ENDPOINT_VISIONARIOS= self.remoteConfig[@"ENDPOINT_VISIONARIOS"].stringValue;
                ENDPOINT_ENCUESTAS= self.remoteConfig[@"ENDPOINT_ENCUESTAS"].stringValue;
                ENDPOINT_STAYHOME= self.remoteConfig[@"ENDPOINT_STAYHOME"].stringValue;
                BLOCK_STAYHOME= self.remoteConfig[@"BLOCK_STAYHOME"].stringValue;
                BLOCK_COVID_SURVEY= self.remoteConfig[@"BLOCK_COVID_SURVEY"].stringValue;
                BLOCK_QR= self.remoteConfig[@"BLOCK_QR"].stringValue;
                ENDPOINT_QR= self.remoteConfig[@"ENDPOINT_QR"].stringValue;
                ENDPOINT_SECTION_TIME= self.remoteConfig[@"ENDPOINT_SECTION_TIME"].stringValue;
                ENDPOINT_HOLIDAY_BONUS= self.remoteConfig[@"ENDPOINT_HOLIDAY_BONUS"].stringValue;
                ENDPOINT__ADDITIONALS= self.remoteConfig[@"ENDPOINT__ADDITIONALS"].stringValue;
                BLOCK_MESSAGE_PROFILE= self.remoteConfig[@"BLOCK_MESSAGE_PROFILE"].stringValue;
                BLOCK_MESSAGE_SAVINGS= self.remoteConfig[@"BLOCK_MESSAGE_SAVINGS"].stringValue;
                BLOCK_MESSAGE_PAYSHEET= self.remoteConfig[@"BLOCK_MESSAGE_PAYSHEET"].stringValue;
                BLOCK_MESSAGE_CARTASCONFIG= self.remoteConfig[@"BLOCK_MESSAGE_CARTASCONFIG"].stringValue;
                BLOCK_MESSAGE_BENEFICIOS= self.remoteConfig[@"BLOCK_MESSAGE_BENEFICIOS"].stringValue;
                BLOCK_MESSAGE_TRAVEL_EXPENSES= self.remoteConfig[@"BLOCK_MESSAGE_TRAVEL_EXPENSES"].stringValue;
                BLOCK_MESSAGE_HOLIDAYS= self.remoteConfig[@"BLOCK_MESSAGE_HOLIDAYS"].stringValue;
                BLOCK_MESSAGE_VISIONARIOS= self.remoteConfig[@"BLOCK_MESSAGE_VISIONARIOS"].stringValue;
                BLOCK_MESSAGE_COMUNICADOS= self.remoteConfig[@"BLOCK_MESSAGE_COMUNICADOS"].stringValue;
                BLOCK_MESSAGE_ENCUESTAS= self.remoteConfig[@"BLOCK_MESSAGE_ENCUESTAS"].stringValue;
                BLOCK_MESSAGE_COLLAGE= self.remoteConfig[@"BLOCK_MESSAGE_COLLAGE"].stringValue;
                BLOCK_MESSAGE_QR= self.remoteConfig[@"BLOCK_MESSAGE_QR"].stringValue;
                BLOCK_MESSAGE_STAYHOME= self.remoteConfig[@"BLOCK_MESSAGE_STAYHOME"].stringValue;
                BLOCK_MESSAGE_COVID_SURVEY= self.remoteConfig[@"BLOCK_MESSAGE_COVID_SURVEY"].stringValue;
                END_POINT_WEATHER= self.remoteConfig[@"END_POINT_WEATHER"].stringValue;
                BLOCK_WHEATER= self.remoteConfig[@"BLOCK_WHEATER"].stringValue;
                TITLE_WHEATHER= self.remoteConfig[@"TITLE_WHEATHER"].stringValue;
                URL_LINEA_DE_DENUNCIA= self.remoteConfig[@"URL_LINEA_DE_DENUNCIA"].stringValue;
                BLOCK_LINEA_DE_DENUNCIA= self.remoteConfig[@"BLOCK_LINEA_DE_DENUNCIA"].stringValue;
                URL_COCREA= self.remoteConfig[@"URL_COCREA"].stringValue;
                BLOCK_COCREA= self.remoteConfig[@"BLOCK_COCREA"].stringValue;
                URL_COCREA_STORE= self.remoteConfig[@"URL_COCREA_STORE"].stringValue;
                TITLE_COCREA= self.remoteConfig[@"TITLE_COCREA"].stringValue;
                BLOCK_FUND_WITHDRAW= self.remoteConfig[@"BLOCK_FUND_WITHDRAW"].stringValue;
                BLOCK_FUND_PAY= self.remoteConfig[@"BLOCK_FUND_PAY"].stringValue;
                BLOCK_FUND_ADDITIONALS= self.remoteConfig[@"BLOCK_FUND_ADDITIONALS"].stringValue;
                BLOCK_LETTER_PROOF= self.remoteConfig[@"BLOCK_LETTER_PROOF"].stringValue;
                BLOCK_LETTER_VISA= self.remoteConfig[@"BLOCK_LETTER_VISA"].stringValue;
                BLOCK_LETTER_INFONAVIT= self.remoteConfig[@"BLOCK_LETTER_INFONAVIT"].stringValue;
                BLOCK_LETTER_IMSS= self.remoteConfig[@"BLOCK_LETTER_IMSS"].stringValue;
                BLOCK_LETTER_KINDER= self.remoteConfig[@"BLOCK_LETTER_KINDER"].stringValue;
                BLOCK_VOUCHER_PAYROLL= self.remoteConfig[@"BLOCK_VOUCHER_PAYROLL"].stringValue;
                BLOCK_VOUCHER_BONUS= self.remoteConfig[@"BLOCK_VOUCHER_BONUS"].stringValue;
                BLOCK_VOUCHER_GAS= self.remoteConfig[@"BLOCK_VOUCHER_GAS"].stringValue;
                BLOCK_VOUCHER_PTU= self.remoteConfig[@"BLOCK_VOUCHER_PTU"].stringValue;
                BLOCK_VOUCHER_ALLOWANCE= self.remoteConfig[@"BLOCK_VOUCHER_ALLOWANCE"].stringValue;
                BLOCK_VOUCHER_FUND= self.remoteConfig[@"BLOCK_VOUCHER_FUND"].stringValue;
                BLOCK_TRAVEL_MANAGER_AUTHORIZE= self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_AUTHORIZE"].stringValue;
                BLOCK_TRAVEL_MANAGER_CONTROLS= self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_CONTROLS"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_REQUEST= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_REQUEST"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_CALENDAR= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_CALENDAR"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_ADDITIONAL= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL"].stringValue;
                BLOCK_FUND_WITHDRAW_MESSAGE= self.remoteConfig[@"BLOCK_FUND_WITHDRAW_MESSAGE"].stringValue;
                BLOCK_FUND_PAY_MESSAGE= self.remoteConfig[@"BLOCK_FUND_PAY_MESSAGE"].stringValue;
                BLOCK_FUND_ADDITIONALS_MESSAGE= self.remoteConfig[@"BLOCK_FUND_ADDITIONALS_MESSAGE"].stringValue;
                BLOCK_LETTER_PROOF_MEESAGE= self.remoteConfig[@"BLOCK_LETTER_PROOF_MEESAGE"].stringValue;
                BLOCK_LETTER_VISA_MEESAGE= self.remoteConfig[@"BLOCK_LETTER_VISA_MEESAGE"].stringValue;
                BLOCK_LETTER_INFONAVIT_MESSAGE= self.remoteConfig[@"BLOCK_LETTER_INFONAVIT_MESSAGE"].stringValue;
                BLOCK_LETTER_IMSS_MESSAGE= self.remoteConfig[@"BLOCK_LETTER_IMSS_MESSAGE"].stringValue;
                BLOCK_LETTER_KINDER_MESSAGE= self.remoteConfig[@"BLOCK_LETTER_KINDER_MESSAGE"].stringValue;
                BLOCK_VOUCHER_PAYROLL_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_PAYROLL_MESSAGE"].stringValue;
                BLOCK_VOUCHER_BONUS_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_BONUS_MESSAGE"].stringValue;
                BLOCK_VOUCHER_GAS_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_GAS_MESSAGE"].stringValue;
                BLOCK_VOUCHER_PTU_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_PTU_MESSAGE"].stringValue;
                BLOCK_VOUCHER_ALLOWANCE_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_ALLOWANCE_MESSAGE"].stringValue;
                BLOCK_VOUCHER_FUND_MESSAGE= self.remoteConfig[@"BLOCK_VOUCHER_FUND_MESSAGE"].stringValue;
                BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE= self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE"].stringValue;
                BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE= self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE"].stringValue;
                BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE= self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE"].stringValue;
                ENDPOINT_BENEFIT_CODE= self.remoteConfig[@"ENDPOINT_BENEFIT_CODE"].stringValue;
                ENDPOINT_MYMOVEMENTS= self.remoteConfig[@"ENDPOINT_MYMOVEMENTS"].stringValue;
                BLOCK_MYMOVEMENTS= self.remoteConfig[@"BLOCK_MYMOVEMENTS"].stringValue;
                BLOCK_MYMOVEMENTS_MESSAGE= self.remoteConfig[@"BLOCK_MYMOVEMENTS_MESSAGE"].stringValue;
                ENDPOINT_VACANT= self.remoteConfig[@"ENDPOINT_VACANT"].stringValue;
                BLOCK_VACANT= self.remoteConfig[@"BLOCK_VACANT"].stringValue;
                BLOCK_VACANT_MESSAGE= self.remoteConfig[@"BLOCK_VACANT_MESSAGE"].stringValue;
                ENDPOINT_LOGIN_APPS= self.remoteConfig[@"ENDPOINT_LOGIN_APPS"].stringValue;
                BLOCK_CALCULATOR= self.remoteConfig[@"BLOCK_CALCULATOR"].stringValue;
                BLOCK_MESSAGE_CALCULATOR= self.remoteConfig[@"BLOCK_MESSAGE_CALCULATOR"].stringValue;
                ENDPOINT_CALCULATOR= self.remoteConfig[@"ENDPOINT_CALCULATOR"].stringValue;
                ENDPOINT_CALCULATOR_WEEKS= self.remoteConfig[@"ENDPOINT_CALCULATOR_WEEKS"].stringValue;
                ENDPOINT_CALCULATOR_STEP= self.remoteConfig[@"ENDPOINT_CALCULATOR_STEP"].stringValue;
                ENDPOINT_CALCULATOR_RATING= self.remoteConfig[@"ENDPOINT_CALCULATOR_RATING"].stringValue;
                ENDPOINT_CALCULATOR_ESTIMATE= self.remoteConfig[@"ENDPOINT_CALCULATOR_ESTIMATE"].stringValue;
                ENDPOINT_NOMINA= self.remoteConfig[@"ENDPOINT_NOMINA"].stringValue;
                ENDPOINT_SAVING_FUND= self.remoteConfig[@"ENDPOINT_SAVING_FUND"].stringValue;
                ENDPOINT_GAS= self.remoteConfig[@"ENDPOINT_GAS"].stringValue;
                ENDPOINT_UTILITIES= self.remoteConfig[@"ENDPOINT_UTILITIES"].stringValue;
                ENDPOINT_PENSION= self.remoteConfig[@"ENDPOINT_PENSION"].stringValue;
                ENDPOINT_BONUS= self.remoteConfig[@"ENDPOINT_BONUS"].stringValue;
                ENDPOINT_VOUCHERS= self.remoteConfig[@"ENDPOINT_VOUCHERS"].stringValue;
                ENDPOINT_GET_HOLIDAY_BONUS= self.remoteConfig[@"ENDPOINT_GET_HOLIDAY_BONUS"].stringValue;
                ENDPOINT_HOLIDAY_BONUS_DATES= self.remoteConfig[@"ENDPOINT_HOLIDAY_BONUS_DATES"].stringValue;
                ENDPOINT_SAVE_HOLIDAY_BONUS= self.remoteConfig[@"ENDPOINT_SAVE_HOLIDAY_BONUS"].stringValue;
                ENDPOINT_HOLIDAYS= self.remoteConfig[@"ENDPOINT_HOLIDAYS"].stringValue;
                ENDPOINT_HOLIDAYS_GERENTES= self.remoteConfig[@"ENDPOINT_HOLIDAYS_GERENTES"].stringValue;
                USER_ACCESS= self.remoteConfig[@"USER_ACCESS"].stringValue;

                links_externos = self.remoteConfig[@"links_externos"].JSONValue;
                ZENDEX_HORARIO_CONFIG = self.remoteConfig[@"ZENDEX_HORARIO_CONFIG"].JSONValue;
                configuracion_general = self.remoteConfig[@"configuracion_general"].JSONValue;
                CONFIGURACION_INE = self.remoteConfig[@"CONFIGURACION_INE"].JSONValue;


                [[NSUserDefaults standardUserDefaults] setObject:@"ALL" forKey:@"regionCode"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"CONFIGURACION_INE"].JSONValue forKey:@"CONFIGURACION_INE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"URL_MAIN"].stringValue forKey:@"URL_MAIN"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_LOGIN"].stringValue forKey:@"ENDPOINT_LOGIN"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_PROFILE"].stringValue forKey:@"ENDPOINT_PROFILE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_SAVINGS"].stringValue forKey:@"ENDPOINT_SAVINGS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_PAYSHEET"].stringValue forKey:@"ENDPOINT_PAYSHEET"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CARTASCONFIG"].stringValue forKey:@"ENDPOINT_CARTASCONFIG"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CARTASGENERAR"].stringValue forKey:@"ENDPOINT_CARTASGENERAR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_PREVIEW"].stringValue forKey:@"ENDPOINT_PREVIEW"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_VALIDARFIRMA"].stringValue forKey:@"ENDPOINT_VALIDARFIRMA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_BENEFICIOS"].stringValue forKey:@"ENDPOINT_BENEFICIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_WITHDRAWSAVINGS"].stringValue forKey:@"ENDPOINT_WITHDRAWSAVINGS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES"].stringValue forKey:@"ENDPOINT_TRAVEL_EXPENSES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES_COLABORATOR"].stringValue forKey:@"ENDPOINT_TRAVEL_EXPENSES_COLABORATOR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_TRAVEL_EXPENSES_GTE"].stringValue forKey:@"ENDPOINT_TRAVEL_EXPENSES_GTE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_INE"].stringValue forKey:@"ENDPOINT_INE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_SAVINGS"].stringValue forKey:@"BLOCK_SAVINGS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_PAYSHEET"].stringValue forKey:@"BLOCK_PAYSHEET"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_CARTASCONFIG"].stringValue forKey:@"BLOCK_CARTASCONFIG"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_BENEFICIOS"].stringValue forKey:@"BLOCK_BENEFICIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_TRAVEL_EXPENSES"].stringValue forKey:@"BLOCK_TRAVEL_EXPENSES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS"].stringValue forKey:@"BLOCK_HOLIDAYS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_PROFILE"].stringValue forKey:@"BLOCK_PROFILE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VISIONARIOS"].stringValue forKey:@"BLOCK_VISIONARIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_COMUNICADOS"].stringValue forKey:@"BLOCK_COMUNICADOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_ENCUESTAS"].stringValue forKey:@"BLOCK_ENCUESTAS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HUELLASAD"].stringValue forKey:@"BLOCK_HUELLASAD"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"MESSAGE_FOR_BLOCK"].stringValue forKey:@"MESSAGE_FOR_BLOCK"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_COLLAGE"].stringValue forKey:@"ENDPOINT_COLLAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_COLLAGE"].stringValue forKey:@"BLOCK_COLLAGE"];
                //[[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_HOME"].stringValue forKey:@"ENDPOINT_HOME"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_COMUNICADOS"].stringValue forKey:@"ENDPOINT_COMUNICADOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_VISIONARIOS"].stringValue forKey:@"ENDPOINT_VISIONARIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_ENCUESTAS"].stringValue forKey:@"ENDPOINT_ENCUESTAS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_STAYHOME"].stringValue forKey:@"ENDPOINT_STAYHOME"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_STAYHOME"].stringValue forKey:@"BLOCK_STAYHOME"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_COVID_SURVEY"].stringValue forKey:@"BLOCK_COVID_SURVEY"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_QR"].stringValue forKey:@"BLOCK_QR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_QR"].stringValue forKey:@"ENDPOINT_QR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_SECTION_TIME"].stringValue forKey:@"ENDPOINT_SECTION_TIME"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_HOLIDAY_BONUS"].stringValue forKey:@"ENDPOINT_HOLIDAY_BONUS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT__ADDITIONALS"].stringValue forKey:@"ENDPOINT__ADDITIONALS"];

                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_PROFILE"].stringValue forKey:@"BLOCK_MESSAGE_PROFILE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_SAVINGS"].stringValue forKey:@"BLOCK_MESSAGE_SAVINGS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_PAYSHEET"].stringValue forKey:@"BLOCK_MESSAGE_PAYSHEET"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_CARTASCONFIG"].stringValue forKey:@"BLOCK_MESSAGE_CARTASCONFIG"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_BENEFICIOS"].stringValue forKey:@"BLOCK_MESSAGE_BENEFICIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_TRAVEL_EXPENSES"].stringValue forKey:@"BLOCK_MESSAGE_TRAVEL_EXPENSES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_HOLIDAYS"].stringValue forKey:@"BLOCK_MESSAGE_HOLIDAYS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_VISIONARIOS"].stringValue forKey:@"BLOCK_MESSAGE_VISIONARIOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_COMUNICADOS"].stringValue forKey:@"BLOCK_MESSAGE_COMUNICADOS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_ENCUESTAS"].stringValue forKey:@"BLOCK_MESSAGE_ENCUESTAS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_COLLAGE"].stringValue forKey:@"BLOCK_MESSAGE_COLLAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_QR"].stringValue forKey:@"BLOCK_MESSAGE_QR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_STAYHOME"].stringValue forKey:@"BLOCK_MESSAGE_STAYHOME"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_COVID_SURVEY"].stringValue forKey:@"BLOCK_MESSAGE_COVID_SURVEY"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"END_POINT_WEATHER"].stringValue forKey:@"END_POINT_WEATHER"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_WHEATER"].stringValue forKey:@"BLOCK_WHEATER"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"TITLE_WHEATHER"].stringValue forKey:@"TITLE_WHEATHER"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"URL_LINEA_DE_DENUNCIA"].stringValue forKey:@"URL_LINEA_DE_DENUNCIA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LINEA_DE_DENUNCIA"].stringValue forKey:@"BLOCK_LINEA_DE_DENUNCIA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"URL_COCREA"].stringValue forKey:@"URL_COCREA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_COCREA"].stringValue forKey:@"BLOCK_COCREA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"URL_COCREA_STORE"].stringValue forKey:@"URL_COCREA_STORE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"TITLE_COCREA"].stringValue forKey:@"TITLE_COCREA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_WITHDRAW"].stringValue forKey:@"BLOCK_FUND_WITHDRAW"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_PAY"].stringValue forKey:@"BLOCK_FUND_PAY"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_ADDITIONALS"].stringValue forKey:@"BLOCK_FUND_ADDITIONALS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_PROOF"].stringValue forKey:@"BLOCK_LETTER_PROOF"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_VISA"].stringValue forKey:@"BLOCK_LETTER_VISA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_CREDIT"].stringValue forKey:@"BLOCK_LETTER_CREDIT"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_INFONAVIT"].stringValue forKey:@"BLOCK_LETTER_INFONAVIT"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_IMSS"].stringValue forKey:@"BLOCK_LETTER_IMSS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_KINDER"].stringValue forKey:@"BLOCK_LETTER_KINDER"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_PAYROLL"].stringValue forKey:@"BLOCK_VOUCHER_PAYROLL"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_BONUS"].stringValue forKey:@"BLOCK_VOUCHER_BONUS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_GAS"].stringValue forKey:@"BLOCK_VOUCHER_GAS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_PTU"].stringValue forKey:@"BLOCK_VOUCHER_PTU"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_ALLOWANCE"].stringValue forKey:@"BLOCK_VOUCHER_ALLOWANCE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_FUND"].stringValue forKey:@"BLOCK_VOUCHER_FUND"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_AUTHORIZE"].stringValue forKey:@"BLOCK_TRAVEL_MANAGER_AUTHORIZE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_CONTROLS"].stringValue forKey:@"BLOCK_TRAVEL_MANAGER_CONTROLS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_REQUEST"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_REQUEST"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_CALENDAR"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_CALENDAR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL"];

                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_WITHDRAW_MESSAGE"].stringValue forKey:@"BLOCK_FUND_WITHDRAW_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_PAY_MESSAGE"].stringValue forKey:@"BLOCK_FUND_PAY_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_FUND_ADDITIONALS_MESSAGE"].stringValue forKey:@"BLOCK_FUND_ADDITIONALS_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_PROOF_MEESAGE"].stringValue forKey:@"BLOCK_LETTER_PROOF_MEESAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_VISA_MEESAGE"].stringValue forKey:@"BLOCK_LETTER_VISA_MEESAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_CREDIT_MESSAGE"].stringValue forKey:@"BLOCK_LETTER_CREDIT_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_INFONAVIT_MESSAGE"].stringValue forKey:@"BLOCK_LETTER_INFONAVIT_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_IMSS_MESSAGE"].stringValue forKey:@"BLOCK_LETTER_IMSS_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_KINDER_MESSAGE"].stringValue forKey:@"BLOCK_LETTER_KINDER_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_PAYROLL_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_PAYROLL_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_BONUS_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_BONUS_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_GAS_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_GAS_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_PTU_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_PTU_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_ALLOWANCE_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_ALLOWANCE_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VOUCHER_FUND_MESSAGE"].stringValue forKey:@"BLOCK_VOUCHER_FUND_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE"].stringValue forKey:@"BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE"].stringValue forKey:@"BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE"].stringValue forKey:@"BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_BENEFIT_CODE"].stringValue forKey:@"ENDPOINT_BENEFIT_CODE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_MYMOVEMENTS"].stringValue forKey:@"ENDPOINT_MYMOVEMENTS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MYMOVEMENTS"].stringValue forKey:@"BLOCK_MYMOVEMENTS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MYMOVEMENTS_MESSAGE"].stringValue forKey:@"BLOCK_MYMOVEMENTS_MESSAGE"];

                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_VACANT"].stringValue forKey:@"ENDPOINT_VACANT"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VACANT"].stringValue forKey:@"BLOCK_VACANT"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_CELULA_ICON"].stringValue forKey:@"BLOCK_CELULA_ICON"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_BADGE"].stringValue forKey:@"BLOCK_BADGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_VACANT_MESSAGE"].stringValue forKey:@"BLOCK_VACANT_MESSAGE"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_LOGIN_APPS"].stringValue forKey:@"ENDPOINT_LOGIN_APPS"];

                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_CALCULATOR"].stringValue forKey:@"BLOCK_CALCULATOR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_MESSAGE_CALCULATOR"].stringValue forKey:@"BLOCK_MESSAGE_CALCULATOR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_BIENESTAR_INTEGRAL"].stringValue forKey:@"BLOCK_BIENESTAR_INTEGRAL"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CALCULATOR"].stringValue forKey:@"ENDPOINT_CALCULATOR"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CALCULATOR_WEEKS"].stringValue forKey:@"ENDPOINT_CALCULATOR_WEEKS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CALCULATOR_STEP"].stringValue forKey:@"ENDPOINT_CALCULATOR_STEP"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CALCULATOR_RATING"].stringValue forKey:@"ENDPOINT_CALCULATOR_RATING"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_CALCULATOR_ESTIMATE"].stringValue forKey:@"ENDPOINT_CALCULATOR_ESTIMATE"];
                //Nomina
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_NOMINA"].stringValue forKey:@"ENDPOINT_NOMINA"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_SAVING_FUND"].stringValue forKey:@"ENDPOINT_SAVING_FUND"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_GAS"].stringValue forKey:@"ENDPOINT_GAS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_UTILITIES"].stringValue forKey:@"ENDPOINT_UTILITIES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_PENSION"].stringValue forKey:@"ENDPOINT_PENSION"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_BONUS"].stringValue forKey:@"ENDPOINT_BONUS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_VOUCHERS"].stringValue forKey:@"ENDPOINT_VOUCHERS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"links_externos"].JSONValue forKey:@"links_externos"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ZENDEX_HORARIO_CONFIG"].JSONValue forKey:@"ZENDEX_HORARIO_CONFIG"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"configuracion_general"].JSONValue forKey:@"configuracion_general"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                //PRIMA VACACIONAL
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_GET_HOLIDAY_BONUS"].stringValue forKey:@"ENDPOINT_GET_HOLIDAY_BONUS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_HOLIDAY_BONUS_DATES"].stringValue forKey:@"ENDPOINT_HOLIDAY_BONUS_DATES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_SAVE_HOLIDAY_BONUS"].stringValue forKey:@"ENDPOINT_SAVE_HOLIDAY_BONUS"];
                //Vacaciones
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_HOLIDAYS"].stringValue forKey:@"ENDPOINT_HOLIDAYS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"ENDPOINT_HOLIDAYS_GERENTES"].stringValue forKey:@"ENDPOINT_HOLIDAYS_GERENTES"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"BLOCK_LETTER_SELLO"].stringValue forKey:@"BLOCK_LETTER_SELLO"];
                //permisos por usuarios
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"USER_ACCESS"].stringValue forKey:@"USER_ACCESS"];
                [[NSUserDefaults standardUserDefaults] setObject:self.remoteConfig[@"URL_MAINV2"].stringValue forKey:@"URL_MAIN_V2"];
                FIRRemoteConfigValue *configValue = [self.remoteConfig configValueForKey:@"Endpoints_V2"];
                NSData *configData = configValue.dataValue;
                NSLog(@"--- RESULTADO --- Json: %@", configData);

                if (configData != nil && configData.length > 0) {
                    NSError *jsonError = nil;

                    NSDictionary *rootDict = [NSJSONSerialization JSONObjectWithData:configData
                                                                             options:kNilOptions
                                                                               error:&jsonError];

                    if (!jsonError && [rootDict isKindOfClass:[NSDictionary class]]) {

                        NSDictionary *clbHome = rootDict[@"clb-home"];
                        if ([clbHome isKindOfClass:[NSDictionary class]]) {

                            NSDictionary *endpoints = clbHome[@"endpoints"];
                            if ([endpoints isKindOfClass:[NSDictionary class]]) {

                                ENDPOINT_HOME = endpoints[@"home"];
                                [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"home"] forKey:@"ENDPOINT_HOME"];
                            }
                        }

                        // clb-perfil: endpoints de perfil y huellas v2
                        NSDictionary *clbPerfil = rootDict[@"clb-perfil"];
                        if ([clbPerfil isKindOfClass:[NSDictionary class]]) {
                            NSDictionary *perfilEndpoints = clbPerfil[@"endpoints"];
                            if ([perfilEndpoints isKindOfClass:[NSDictionary class]]) {
                                [[NSUserDefaults standardUserDefaults] setObject:perfilEndpoints[@"profile"] forKey:@"ENDPOINT_PROFILE_V2"];
                                [[NSUserDefaults standardUserDefaults] setObject:perfilEndpoints[@"fingerprints"] forKey:@"ENDPOINT_FINGERPRINTS_V2"];
                            }
                        }

                        // clb-visionarios: endpoints de videos, stayhome, comunicados y encuestas v2
                        NSDictionary *clbVisionarios = rootDict[@"clb-visionarios"];
                        if ([clbVisionarios isKindOfClass:[NSDictionary class]]) {
                            NSDictionary *visionariosEndpoints = clbVisionarios[@"endpoints"];
                            if ([visionariosEndpoints isKindOfClass:[NSDictionary class]]) {
                                if (visionariosEndpoints[@"videos"]) {
                                    ENDPOINT_VISIONARIOS = visionariosEndpoints[@"videos"];
                                    [[NSUserDefaults standardUserDefaults] setObject:visionariosEndpoints[@"videos"]
                                                                              forKey:@"ENDPOINT_VISIONARIOS"];
                                }
                                if (visionariosEndpoints[@"stayhome"]) {
                                    ENDPOINT_STAYHOME = visionariosEndpoints[@"stayhome"];
                                    [[NSUserDefaults standardUserDefaults] setObject:visionariosEndpoints[@"stayhome"]
                                                                              forKey:@"ENDPOINT_STAYHOME"];
                                                                              
                                }
                                if (visionariosEndpoints[@"comunicados"]) {
                                    ENDPOINT_COMUNICADOS = visionariosEndpoints[@"comunicados"];
                                    [[NSUserDefaults standardUserDefaults] setObject:visionariosEndpoints[@"comunicados"]
                                                                              forKey:@"ENDPOINT_COMUNICADOS"];
                                }
                                if (visionariosEndpoints[@"encuestas"]) {
                                    ENDPOINT_ENCUESTAS = visionariosEndpoints[@"encuestas"];
                                    [[NSUserDefaults standardUserDefaults] setObject:visionariosEndpoints[@"encuestas"]
                                                                              forKey:@"ENDPOINT_ENCUESTAS"];
                                }
                            }
                            if (clbVisionarios[@"api-version"]) {
                                [[NSUserDefaults standardUserDefaults] setObject:clbVisionarios[@"api-version"]
                                                                          forKey:@"CLB_VISIONARIOS_API_VERSION"];
                            }
                        }

                        NSDictionary *clbNomina = rootDict[@"clb-nomina"];
                        if ([clbNomina isKindOfClass:[NSDictionary class]]) {
                            NSString *apiVersion = clbNomina[@"api-version"];
                            if ([apiVersion isKindOfClass:[NSString class]] && apiVersion.length > 0) {
                                VERSION_NOMINA = apiVersion;
                                [[NSUserDefaults standardUserDefaults] setObject:apiVersion forKey:@"VERSION_NOMINA"];
                            }
                            NSDictionary *nominaEndpoints = clbNomina[@"endpoints"];
                            if ([nominaEndpoints isKindOfClass:[NSDictionary class]]) {
                                NSString *available = nominaEndpoints[@"available"];
                                if ([available isKindOfClass:[NSString class]] && available.length > 0) {
                                    ENDPOINT_NOMINA_AVAILABLE = available;
                                    [[NSUserDefaults standardUserDefaults] setObject:available forKey:@"ENDPOINT_NOMINA_AVAILABLE"];
                                }
                                NSString *dates = nominaEndpoints[@"dates"];
                                if ([dates isKindOfClass:[NSString class]] && dates.length > 0) {
                                    ENDPOINT_NOMINA_DATES = dates;
                                    [[NSUserDefaults standardUserDefaults] setObject:dates forKey:@"ENDPOINT_NOMINA_DATES"];
                                }
                                NSString *detail = nominaEndpoints[@"detail"];
                                if ([detail isKindOfClass:[NSString class]] && detail.length > 0) {
                                    ENDPOINT_NOMINA_DETAIL = detail;
                                    [[NSUserDefaults standardUserDefaults] setObject:detail forKey:@"ENDPOINT_NOMINA_DETAIL"];
                                }
                            }
                        }
                        NSDictionary *clbCartas = rootDict[@"clb-cartas"];
                        if ([clbCartas isKindOfClass:[NSDictionary class]]) {
                            NSDictionary *endpoints = clbCartas[@"endpoints"];
                            if ([endpoints isKindOfClass:[NSDictionary class]]) {
                                if (endpoints[@"initial-data"]) {
                                    ENDPOINT_CARTASCONFIG = endpoints[@"initial-data"];
                                    [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"initial-data"] forKey:@"ENDPOINT_CARTASCONFIG"];
                                                                                    }
                                if (endpoints[@"generate-letter"]) {
                                    ENDPOINT_CARTASGENERAR = endpoints[@"generate-letter"];
                                    [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"generate-letter"] forKey:@"ENDPOINT_CARTASGENERAR"];
                                                                                    }
                                if (endpoints[@"preview"]) {
                                    ENDPOINT_PREVIEW = endpoints[@"preview"];
                                    [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"preview"] forKey:@"ENDPOINT_PREVIEW"];
                                                                                    }
                                if (endpoints[@"remaining-letters"]) {
                                    ENDPOINT_VALIDARFIRMA = endpoints[@"remaining-letters"];
                                    [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"remaining-letters"] forKey:@"ENDPOINT_VALIDARFIRMA"];
                                                                                    }
                                                                                }
                                                                            }

                        // clb-fondo: 9 rutas REST de cpl-colaborapp-fondo-exp-api (BasePath /colaborapp/savings-fund/api)
                        NSDictionary *clbFondo = rootDict[@"clb-fondo"];
                        if ([clbFondo isKindOfClass:[NSDictionary class]]) {
                            NSString *fondoApiVersion = clbFondo[@"api-version"];
                            if ([fondoApiVersion isKindOfClass:[NSString class]] && fondoApiVersion.length > 0) {
                                VERSION_FONDO = fondoApiVersion;
                                [[NSUserDefaults standardUserDefaults] setObject:fondoApiVersion forKey:@"VERSION_FONDO"];
                            }
                            NSDictionary *fondoEndpoints = clbFondo[@"endpoints"];
                            if ([fondoEndpoints isKindOfClass:[NSDictionary class]]) {
                                NSArray<NSArray<NSString *> *> *fondoKeys = @[
                                    @[@"savings-margins", @"ENDPOINT_FONDO_SAVINGS_MARGINS"],
                                    @[@"withdrawal-info", @"ENDPOINT_FONDO_WITHDRAWAL_INFO"],
                                    @[@"withdrawal-save", @"ENDPOINT_FONDO_WITHDRAWAL_SAVE"],
                                    @[@"deposit-pending", @"ENDPOINT_FONDO_DEPOSIT_PENDING"],
                                    @[@"payment-format", @"ENDPOINT_FONDO_PAYMENT_FORMAT"],
                                    @[@"deposit-save", @"ENDPOINT_FONDO_DEPOSIT_SAVE"],
                                    @[@"additional-savings-info", @"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_INFO"],
                                    @[@"additional-savings-save", @"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_SAVE"],
                                    @[@"movimientos", @"ENDPOINT_FONDO_MOVIMIENTOS_V2"],
                                ];
                                for (NSArray<NSString *> *pair in fondoKeys) {
                                    NSString *jsonKey = pair[0];
                                    NSString *udKey   = pair[1];
                                    NSString *value = fondoEndpoints[jsonKey];
                                    if ([value isKindOfClass:[NSString class]] && value.length > 0) {
                                        [[NSUserDefaults standardUserDefaults] setObject:value forKey:udKey];
                                        if ([udKey isEqualToString:@"ENDPOINT_FONDO_SAVINGS_MARGINS"]) ENDPOINT_FONDO_SAVINGS_MARGINS = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_WITHDRAWAL_INFO"]) ENDPOINT_FONDO_WITHDRAWAL_INFO = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_WITHDRAWAL_SAVE"]) ENDPOINT_FONDO_WITHDRAWAL_SAVE = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_DEPOSIT_PENDING"]) ENDPOINT_FONDO_DEPOSIT_PENDING = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_PAYMENT_FORMAT"]) ENDPOINT_FONDO_PAYMENT_FORMAT = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_DEPOSIT_SAVE"]) ENDPOINT_FONDO_DEPOSIT_SAVE = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_INFO"]) ENDPOINT_FONDO_ADDITIONAL_SAVINGS_INFO = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_SAVE"]) ENDPOINT_FONDO_ADDITIONAL_SAVINGS_SAVE = value;
                                        else if ([udKey isEqualToString:@"ENDPOINT_FONDO_MOVIMIENTOS_V2"]) ENDPOINT_FONDO_MOVIMIENTOS_V2 = value;
                                    }
                                }
                            }
                        }

                        NSDictionary *clbMetricas = rootDict[@"clb-metricas"];
                        if ([clbMetricas isKindOfClass:[NSDictionary class]]) {
                            NSDictionary *metricasEndpoints = clbMetricas[@"endpoints"];
                            if ([metricasEndpoints isKindOfClass:[NSDictionary class]]) {
                                NSString *record = metricasEndpoints[@"record"];
                                if ([record isKindOfClass:[NSString class]] && record.length > 0) {
                                    ENDPOINT_SECTION_TIME = record;
                                    [[NSUserDefaults standardUserDefaults] setObject:record forKey:@"ENDPOINT_SECTION_TIME"];
                                }
                            }
                        }

                    } else {
                        NSLog(@"Error al parsear ENDPOINTS_V2: %@", jsonError.localizedDescription);
                    }
                }
                NSLog(@"--- RESULTADO --- Endpoint Home V2: %@", ENDPOINT_HOME);
                onCompleteBLock(error);

                NSLog(@"--- RESULTADO --- Json: %@", configData);

                if (configData != nil && configData.length > 0) {
                    NSError *error = nil;

                    NSDictionary *rootDict = [NSJSONSerialization JSONObjectWithData:configData
                                                                             options:kNilOptions
                                                                               error:&error];

                    if (!error && [rootDict isKindOfClass:[NSDictionary class]]) {

                        NSDictionary *clbHome = rootDict[@"clb-home"];
                        if ([clbHome isKindOfClass:[NSDictionary class]]) {

                            NSDictionary *endpoints = clbHome[@"endpoints"];
                            if ([endpoints isKindOfClass:[NSDictionary class]]) {

                                ENDPOINT_HOME = endpoints[@"home"];
                                [[NSUserDefaults standardUserDefaults] setObject:endpoints[@"home"] forKey:@"ENDPOINT_HOME"];
                            }
                        }

                        // clb-perfil: endpoints de perfil y huellas v2
                        NSDictionary *clbPerfil = rootDict[@"clb-perfil"];
                        if ([clbPerfil isKindOfClass:[NSDictionary class]]) {
                            NSDictionary *perfilEndpoints = clbPerfil[@"endpoints"];
                            if ([perfilEndpoints isKindOfClass:[NSDictionary class]]) {
                                [[NSUserDefaults standardUserDefaults] setObject:perfilEndpoints[@"profile"] forKey:@"ENDPOINT_PROFILE_V2"];
                                [[NSUserDefaults standardUserDefaults] setObject:perfilEndpoints[@"fingerprints"] forKey:@"ENDPOINT_FINGERPRINTS_V2"];
                                ENDPOINT_PROFILE = perfilEndpoints[@"profile"];
                                ENDPOINT__ADDITIONALS = perfilEndpoints[@"fingerprints"];
                            }
                        }
                    } else {
                        NSLog(@"Error al parsear ENDPOINTS_V2: %@", error.localizedDescription);
                    }
                }
                NSLog(@"--- RESULTADO --- Endpoint Home V2: %@", ENDPOINT_HOME);

            }];
        } else {
            onCompleteBLock(error);
            NSLog(@"Config not fetched");
            NSLog(@"Error %@", error.localizedDescription);
        }
    }];
}

+ (NSString *)apiVersionForModule:(NSString *)moduleKey {
    FIRRemoteConfig *remoteConfig = [FIRRemoteConfig remoteConfig];
    FIRRemoteConfigValue *configValue = [remoteConfig configValueForKey:@"Endpoints_V2"];
    NSData *configData = configValue.dataValue;

    if (!configData || configData.length == 0) {
        return @"";
    }

    NSError *error = nil;
    NSDictionary *rootDict = [NSJSONSerialization JSONObjectWithData:configData
                                                             options:kNilOptions
                                                               error:&error];

    if (!error && [rootDict isKindOfClass:[NSDictionary class]]) {
        NSDictionary *moduleDict = rootDict[moduleKey];

        if ([moduleDict isKindOfClass:[NSDictionary class]]) {
            NSString *version = moduleDict[@"api-version"];

            if ([version isKindOfClass:[NSString class]]) {
                return version;
            }
        }
    } else {
        NSLog(@"Error al parsear ENDPOINTS_V2: %@", error.localizedDescription);
    }

    return @"";
}

-(void)setListener
{
    ////NSLog(@"remoteConfig setListener");
    @try {
        __weak __typeof__(self) weakSelf = self;
        [self.remoteConfig addOnConfigUpdateListener:^(FIRRemoteConfigUpdate * _Nonnull configUpdate, NSError * _Nullable error) {
            if (error != nil) {
               // //NSLog(@"Error listening for config updates %@", error.localizedDescription);
            } else {
                __typeof__(self) strongSelf = weakSelf;
                [strongSelf.remoteConfig activateWithCompletion:^(BOOL changed, NSError * _Nullable error) {
                    if (error != nil) {
                      //  //NSLog(@"Activate error %@", error.localizedDescription);
                    }else{
                        for (NSString *key in configUpdate.updatedKeys) {
                            // Accede a cada elemento
                            ////NSLog(@"key: %@", key);
                            if(_remoteConfig[key].JSONValue){
                                ////NSLog(@"New value: %@", _remoteConfig[key].JSONValue);
                                [[NSUserDefaults standardUserDefaults] setObject:_remoteConfig[key].JSONValue forKey:key];
                            }else{
                                ////NSLog(@"New value: %@", _remoteConfig[key].stringValue);
                                [[NSUserDefaults standardUserDefaults] setObject:_remoteConfig[key].stringValue forKey:key];
                            }
                        }
                        [[NSUserDefaults standardUserDefaults] synchronize];
                    }

                }];
            }
        }];
        ////NSLog(@"remoteConfig setListener set ok");
    } @catch (NSException *exception) {
        //NSLog(@"remoteConfig setListener set fail: %@ ", exception);
    }
}


@end

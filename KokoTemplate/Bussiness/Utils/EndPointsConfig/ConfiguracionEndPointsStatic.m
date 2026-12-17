//
//  ConfiguracionEndPointsStatic.m
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 21/02/25.
//  Copyright © 2025 Kokonut. All rights reserved.
//

#import "ConfiguracionEndPointsStatic.h"

#define HOLIDAYS_BASE_URL_VALUE @"https://qa-xapi-vacaciones-v2-ik7c8u.ntmv5b.usa-e1.cloudhub.io/api/v1"

NSString *regionCode = @"";
NSString *URL_MAIN = @"";
NSString *URL_MAINV2 = @"";
NSString *ENDPOINT_LOGIN = @"";
NSString *ENDPOINT_PROFILE = @"";
NSString *ENDPOINT_SAVINGS = @"";
NSString *ENDPOINT_PAYSHEET = @"";
NSString *ENDPOINT_CARTASCONFIG = @"";
NSString *ENDPOINT_CARTASGENERAR = @"";
NSString *ENDPOINT_PREVIEW = @"";
NSString *ENDPOINT_VALIDARFIRMA = @"";
NSString *ENDPOINT_BENEFICIOS = @"";
NSString *ENDPOINT_WITHDRAWSAVINGS = @"";
NSString *ENDPOINT_TRAVEL_EXPENSES = @"";
NSString *ENDPOINT_TRAVEL_EXPENSES_COLABORATOR = @"";
NSString *ENDPOINT_TRAVEL_EXPENSES_GTE = @"";
NSString *ENDPOINT_INE = @"";
NSString *BLOCK_SAVINGS = @"";
NSString *BLOCK_PAYSHEET = @"";
NSString *BLOCK_CARTASCONFIG = @"";
NSString *BLOCK_BENEFICIOS = @"";
NSString *BLOCK_TRAVEL_EXPENSES = @"";
NSString *BLOCK_HOLIDAYS = @"";
NSString *BLOCK_PROFILE = @"";
NSString *BLOCK_VISIONARIOS = @"";
NSString *BLOCK_COMUNICADOS = @"";
NSString *BLOCK_ENCUESTAS = @"";
NSString *BLOCK_HUELLASAD = @"";
NSString *MESSAGE_FOR_BLOCK = @"";
NSString *ENDPOINT_COLLAGE = @"";
NSString *BLOCK_COLLAGE = @"";
NSString *ENDPOINT_HOME = @"";
// --- Comprobantes de Nómina V2 (Endpoints_V2 > clb-nomina) ---
// VERSION_NOMINA: valor de api-version que se manda como header X-Coppel-Version en cada request de nómina.
// Fallback: "v2" (hardcodeado en PayrollsWSFacade) si UserDefaults no tiene el valor aún.
NSString *VERSION_NOMINA = @"";
// ENDPOINT_NOMINA_AVAILABLE: path de /payroll-receipts/available. Se combina con URL_MAINV2.
NSString *ENDPOINT_NOMINA_AVAILABLE = @"";
// ENDPOINT_NOMINA_DATES: path de /payroll-receipts/dates. Se combina con URL_MAINV2.
NSString *ENDPOINT_NOMINA_DATES = @"";
// ENDPOINT_NOMINA_DETAIL: path de /payroll-receipts/detail. Se combina con URL_MAINV2.
NSString *ENDPOINT_NOMINA_DETAIL = @"";
// --- Fondo de Ahorro V2 (Endpoints_V2 > clb-fondo) ---
// VERSION_FONDO: valor de api-version que se manda como header X-Coppel-Version en cada request de fondo.
// Fallback: "v2" (hardcodeado en LoansSavingFoundFacade) si UserDefaults no tiene el valor aún.
// Es el mismo header que fondo-router.js (cpl-colaborapp-fondo-exp-api) usa para decidir si
// enruta al monolito (header ausente) o al BIZ nuevo cpl-colaborapp-fondo-proc-api (header = "v2").
NSString *VERSION_FONDO = @"";
// Los 9 paths siguientes se combinan con URL_MAINV2 (o su fallback) y corresponden 1:1 a las
// rutas del BasePath /colaborapp/savings-fund/api expuesto por cpl-colaborapp-fondo-exp-api.
NSString *ENDPOINT_FONDO_SAVINGS_MARGINS = @"";
NSString *ENDPOINT_FONDO_WITHDRAWAL_INFO = @"";
NSString *ENDPOINT_FONDO_WITHDRAWAL_SAVE = @"";
NSString *ENDPOINT_FONDO_DEPOSIT_PENDING = @"";
NSString *ENDPOINT_FONDO_PAYMENT_FORMAT = @"";
NSString *ENDPOINT_FONDO_DEPOSIT_SAVE = @"";
NSString *ENDPOINT_FONDO_ADDITIONAL_SAVINGS_INFO = @"";
NSString *ENDPOINT_FONDO_ADDITIONAL_SAVINGS_SAVE = @"";
NSString *ENDPOINT_FONDO_MOVIMIENTOS_V2 = @"";
NSString *ENDPOINT_COMUNICADOS = @"";
NSString *ENDPOINT_VISIONARIOS = @"";
NSString *ENDPOINT_ENCUESTAS = @"";
NSString *ENDPOINT_STAYHOME = @"";
NSString *BLOCK_STAYHOME = @"";
NSString *BLOCK_COVID_SURVEY = @"";
NSString *BLOCK_QR = @"";
NSString *ENDPOINT_QR = @"";
NSString *ENDPOINT_SECTION_TIME = @"";
NSString *ENDPOINT_HOLIDAY_BONUS = @"v1/primavacacional/consulta";
NSString *ENDPOINT__ADDITIONALS = @"";
NSString *BLOCK_MESSAGE_PROFILE = @"";
NSString *BLOCK_MESSAGE_SAVINGS = @"";
NSString *BLOCK_MESSAGE_PAYSHEET = @"";
NSString *BLOCK_MESSAGE_CARTASCONFIG = @"";
NSString *BLOCK_MESSAGE_BENEFICIOS = @"";
NSString *BLOCK_MESSAGE_TRAVEL_EXPENSES = @"";
NSString *BLOCK_MESSAGE_HOLIDAYS = @"";
NSString *BLOCK_MESSAGE_VISIONARIOS = @"";
NSString *BLOCK_MESSAGE_COMUNICADOS = @"";
NSString *BLOCK_MESSAGE_ENCUESTAS = @"";
NSString *BLOCK_MESSAGE_COLLAGE = @"";
NSString *BLOCK_MESSAGE_QR = @"";
NSString *BLOCK_MESSAGE_STAYHOME = @"";
NSString *BLOCK_MESSAGE_COVID_SURVEY = @"";
NSString *END_POINT_WEATHER = @"";
NSString *BLOCK_WHEATER = @"";
NSString *TITLE_WHEATHER = @"";
NSString *URL_LINEA_DE_DENUNCIA = @"";
NSString *BLOCK_LINEA_DE_DENUNCIA = @"";
NSString *URL_COCREA = @"";
NSString *BLOCK_COCREA = @"";
NSString *URL_COCREA_STORE = @"";
NSString *TITLE_COCREA = @"";
NSString *BLOCK_FUND_WITHDRAW = @"";
NSString *BLOCK_FUND_PAY = @"";
NSString *BLOCK_FUND_ADDITIONALS = @"";
NSString *BLOCK_LETTER_PROOF = @"";
NSString *BLOCK_LETTER_VISA = @"";
NSString *BLOCK_LETTER_INFONAVIT = @"";
NSString *BLOCK_LETTER_IMSS = @"";
NSString *BLOCK_LETTER_KINDER = @"";
NSString *BLOCK_VOUCHER_PAYROLL = @"";
NSString *BLOCK_VOUCHER_BONUS = @"";
NSString *BLOCK_VOUCHER_GAS = @"";
NSString *BLOCK_VOUCHER_PTU = @"";
NSString *BLOCK_VOUCHER_ALLOWANCE = @"";
NSString *BLOCK_VOUCHER_FUND = @"";
NSString *BLOCK_TRAVEL_MANAGER_AUTHORIZE = @"";
NSString *BLOCK_TRAVEL_MANAGER_CONTROLS = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_REQUEST = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_CALENDAR = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_ADDITIONAL = @"";
NSString *BLOCK_FUND_WITHDRAW_MESSAGE = @"";
NSString *BLOCK_FUND_PAY_MESSAGE = @"";
NSString *BLOCK_FUND_ADDITIONALS_MESSAGE = @"";
NSString *BLOCK_LETTER_PROOF_MEESAGE = @"";
NSString *BLOCK_LETTER_VISA_MEESAGE = @"";
NSString *BLOCK_LETTER_INFONAVIT_MESSAGE = @"";
NSString *BLOCK_LETTER_IMSS_MESSAGE = @"";
NSString *BLOCK_LETTER_KINDER_MESSAGE = @"";
NSString *BLOCK_VOUCHER_PAYROLL_MESSAGE = @"";
NSString *BLOCK_VOUCHER_BONUS_MESSAGE = @"";
NSString *BLOCK_VOUCHER_GAS_MESSAGE = @"";
NSString *BLOCK_VOUCHER_PTU_MESSAGE = @"";
NSString *BLOCK_VOUCHER_ALLOWANCE_MESSAGE = @"";
NSString *BLOCK_VOUCHER_FUND_MESSAGE = @"";
NSString *BLOCK_TRAVEL_MANAGER_AUTHORIZE_MESSAGE = @"";
NSString *BLOCK_TRAVEL_MANAGER_CONTROLS_MESSAGE = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_REQUEST_MESSAGE = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_CALENDAR_MESSAGE = @"";
NSString *BLOCK_HOLIDAYS_MANAGER_ADDITIONAL_MESSAGE = @"";
NSString *ENDPOINT_BENEFIT_CODE = @"";
NSString *ENDPOINT_MYMOVEMENTS = @"";
NSString *BLOCK_MYMOVEMENTS = @"";
NSString *BLOCK_MYMOVEMENTS_MESSAGE = @"";
NSString *ENDPOINT_VACANT = @"";
NSString *BLOCK_VACANT = @"";
NSString *BLOCK_VACANT_MESSAGE = @"";
NSString *ENDPOINT_LOGIN_APPS = @"";
NSString *BLOCK_CALCULATOR = @"";
NSString *BLOCK_MESSAGE_CALCULATOR = @"";
NSString *ENDPOINT_CALCULATOR = @"";
NSString *ENDPOINT_CALCULATOR_WEEKS = @"";
NSString *ENDPOINT_CALCULATOR_STEP = @"";
NSString *ENDPOINT_CALCULATOR_RATING = @"";
NSString *ENDPOINT_CALCULATOR_ESTIMATE = @"";
NSString *ENDPOINT_NOMINA = @"";
NSString *ENDPOINT_SAVING_FUND = @"";
NSString *ENDPOINT_GAS = @"";
NSString *ENDPOINT_UTILITIES = @"";
NSString *ENDPOINT_PENSION = @"";
NSString *ENDPOINT_BONUS = @"";
NSString *ENDPOINT_VOUCHERS = @"";
NSString *ENDPOINT_GET_HOLIDAY_BONUS = @"";
NSString *ENDPOINT_HOLIDAY_BONUS_DATES = @"";
NSString *ENDPOINT_SAVE_HOLIDAY_BONUS = @"";
NSString *ENDPOINT_HOLIDAYS = @"";
NSString *ENDPOINT_HOLIDAYS_GERENTES = @"";
NSString *HOLIDAYS_BASE_URL                    = HOLIDAYS_BASE_URL_VALUE;
NSString *ENDPOINT_SUBSTITUTIONS               = HOLIDAYS_BASE_URL_VALUE @"/employee/substitutes";
NSString *ENDPOINT_HOLIDAY_ROLE_EMPLOYEE       = HOLIDAYS_BASE_URL_VALUE @"/employee/";
NSString *ENDPOINT_SUBSTITUTION_DEPARTMENTS    = HOLIDAYS_BASE_URL_VALUE @"/employee/departments";
NSString *ENDPOINT_SUBSTITUTION_WORKERS_SEARCH = HOLIDAYS_BASE_URL_VALUE @"/workers/search";
NSString *ENDPOINT_HOLIDAYS_SUMMARY            = HOLIDAYS_BASE_URL_VALUE @"/employee/vacations/summary";
NSString *ENDPOINT_HOLIDAYS_CREATE             = HOLIDAYS_BASE_URL_VALUE @"/vacations";
NSString *ENDPOINT_HOLIDAYS_DETAILS            = HOLIDAYS_BASE_URL_VALUE @"/vacations/details";
NSString *ENDPOINT_HOLIDAYS_TYPES              = HOLIDAYS_BASE_URL_VALUE @"/vacations/types";
NSString *ENDPOINT_HOLIDAYS_CANCEL             = HOLIDAYS_BASE_URL_VALUE @"/vacations/cancel";
NSString *ENDPOINT_HOLIDAYS_ACTION             = HOLIDAYS_BASE_URL_VALUE @"/vacations/action";
NSString *ENDPOINT_HOLIDAYS_BALANCE_ADD        = HOLIDAYS_BASE_URL_VALUE @"/vacations/balance/add";
NSString *ENDPOINT_HOLIDAYS_TEAM_DATA          = HOLIDAYS_BASE_URL_VALUE @"/team/data";
NSString *ENDPOINT_EMPLOYEE_PHOTO              = HOLIDAYS_BASE_URL_VALUE @"/team/employee/photo";
NSString *ENDPOINT_HOLIDAYS_CATALOG_REASONS    = HOLIDAYS_BASE_URL_VALUE @"/catalog/reasons";
NSString *HOLIDAYS_ABSENCE_TYPE_ID             = @"300004866585228";
NSString *USER_ACCESS = @"";

NSObject *links_externos = nil;
NSObject *ZENDEX_HORARIO_CONFIG = nil;
NSObject *configuracion_general = nil;
NSObject *CONFIGURACION_INE = nil;

@implementation ConfiguracionEndPointsStatic

@end

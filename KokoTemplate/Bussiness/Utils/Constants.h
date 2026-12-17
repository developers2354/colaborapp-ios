//
//  Constants.h
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Constants : NSObject

//This is an example for define constants
NS_ASSUME_NONNULL_BEGIN

typedef void (^ResponseBlock)(id);
typedef void (^Baseblock)(void);
typedef void (^AlertMessageBlock)(NSString*);

#pragma mark - Firebase Scheme
extern NSString *const FIR_BASE_SCHEME;

#pragma mark - URL´s
extern NSString *const KEY_API_CAPTCHA;
extern NSString *const URL_REGISTER_WITH_MAIL;
extern NSString *const URL_FORGET_PASSWORD;
extern NSString *const URL_SOCIAL_LOGIN;
extern NSString *const URL_LOGIN_WITH_MAIL;
extern NSString *const URL_LEGALS;
extern NSString *const URL_LOGOUT;
extern NSString *const URL_UPDATA_USER_INFO;
extern NSString *const URL_GET_CONTENT;
extern NSString *const URL_GET_FAQ;
extern NSString *const URL_GET_CONTACTS;
extern NSString *const URL_GET_USER_INFO;
extern NSString *const URL_RESTORE_PASSWORD;
extern NSString *const URL_USER_DELETE;
extern NSString *const URL_GET_ALERT_MESSAGES;
extern NSString *const URL_LANGUAGE;
extern NSString *const URL_CONFIGURATION;
extern NSString *const URL_CHANGE_PASSWORD;
extern NSString *const URL_FEATURED_IMAGE;
extern NSString *const URL_GET_TUTORIAL;
extern NSString *const URL_POST_CONTACTS;
extern NSString *const URL_LIST_LANGUAGE;
// COPPEL CARTAS LABORALES
extern NSString *const URL_CARTAS_CONFIG;
extern NSString *const URL_CARTAS_GENERAR;
extern NSString *const URL_CARTAS_VISTAPREVIA;
extern NSString *const URL_CARTAS_VALIDAR_FIRMA;
// COPPEL FONDO AHORRO CONSULTA
extern NSString *const URL_SAVING_FUND;
extern NSString *const URL_WITHDRAWSAVINGS;
// COPPEL PERFIL
extern NSString *const URL_PROFILE;
// COPPEL COMPROBANTES
extern NSString *const URL_COMPROBANTE_NOMINA;
extern NSString *const URL_COMPROBANTES_PAGO;
extern NSString *const URL_COMPROBANTES_NOMINA;
extern NSString *const URL_COMPROBANTE_FONDO;
extern NSString *const URL_COMPROBANTE_GASOLINA;
extern NSString *const URL_COMPROBANTE_UTILIDADES;
extern NSString *const URL_COMPROBANTE_AGUINALDO;
extern NSString *const URL_COMPROBANTE_PENSION;
//COPPEL BENEFICIOS
extern NSString *const URL_BENEFICIOS;
//GASTOS DE VIAJE
extern NSString *const URL_GASTO_DE_VIAJE;
//Vacaciones
extern NSString *const URL_HOLIDAYS;
//Universidad
extern NSString *const URL_COLLAGE;
//COPPEL COMUNICADOS
extern NSString *const URL_NOTICES;
//COPPEL HOME
extern NSString *const URL_HOME;
//COPPEL VISIONARIOS
extern NSString *const URL_VISIONARIOS;
//COPPEL ENCUESTAS
extern NSString *const URL_ENCUESTAS;
//COPPEL QUEDATE EN CASA
extern NSString *const URL_QUEDATECASA;
extern NSString *const URL_VALIDACION_QR;
//COPPEL VISITA SECCION TIEMPO
extern NSString *const URL_SECTION_TIME;
//COPPEL PRIMA VACACIONAL
extern NSString *const URL_HOLIDAY_BONUS;
//COPPEL HUELLAS ADICIONALES
extern NSString *const URL_ADDITIONALS;
//COPPEL CLIMA ORGANIZACIONAL
extern NSString *const URL_WHEATER;
//COPPEL MIS MOVIMIENTOS
extern NSString *const URL_MYMOVEMENTS;
//COPPEL Vacantes
extern NSString *const URL_VACANTS;
//COPPEL LOGIN APPS
extern NSString *const URL_LOGIN_APPS;
//COPPEL Linea de denuncia
extern NSString *const URL_LINEA_DENUNCIA;
//COPPEL Calculadora
extern NSString *const URL_CALCULATOR;
//COPPEL semanas cotizadas
extern NSString *const URL_CALCULATOR_WEEKS;
//COPPEL Servicio pasos
extern NSString *const URL_CALCULATOR_STEP;
//COPPEL rating calculadora
extern NSString *const URL_CALCULATOR_RATING;


#pragma mark - DateFormats
extern NSString *const DEFAULT_DATE_FORMAT;

#pragma mark - Constants
extern NSString *const DEFAULT_URL_DOMAIN;

#pragma mark - AO
extern NSString *const DEFAULT_K;

//Prima vacacional
extern NSString *const URL_GET_HOLIDAYS_BONUS;
extern NSString *const URL_HOLIDAYS_BONUS_DATES;
extern NSString *const URL_SAVE_HOLIDAYS_BONUS;


#define TIME_OUT_REQUEST 60.0
#define TIME_OUT_RESOURCE 60.0

#define IS_IPAD (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
#define IS_IPHONE (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPhone)
#define IS_RETINA ([[UIScreen mainScreen] scale] >= 2.0)

#define SCREEN_WIDTH ([[UIScreen mainScreen] bounds].size.width)
#define SCREEN_HEIGHT ([[UIScreen mainScreen] bounds].size.height)
#define SCREEN_MAX_LENGTH (MAX(SCREEN_WIDTH, SCREEN_HEIGHT))
#define SCREEN_MIN_LENGTH (MIN(SCREEN_WIDTH, SCREEN_HEIGHT))
#define IS_ZOOMED (IS_IPHONE && SCREEN_MAX_LENGTH == 736.0)

#define IS_IPHONE_4_OR_LESS (IS_IPHONE && SCREEN_MAX_LENGTH < 568.0)
#define IS_IPHONE_5 (IS_IPHONE && SCREEN_MAX_LENGTH == 568.0)
#define IS_IPHONE_6 (IS_IPHONE && SCREEN_MAX_LENGTH == 667.0)
#define IS_IPHONE_6P (IS_IPHONE && SCREEN_MAX_LENGTH == 736.0)
#define IS_IPHONE_X (IS_IPHONE && SCREEN_MAX_LENGTH == 812.0)
#define IS_IPHONE_XR (IS_IPHONE && SCREEN_MAX_LENGTH == 896.0)
#define SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(v)  ([[[UIDevice currentDevice] systemVersion] compare:v options:NSNumericSearch] != NSOrderedAscending)

#pragma mark - Regex
extern NSString *const RGX_NUMBERS;
extern NSString *const RGX_EMAIL;
extern NSString *const RGX_EASYPASS;
extern NSString *const RGX_HARDPASS;
extern NSString *const RGX_ALPHA;
extern NSString *const RGX_ALPHANUMERIC;
extern NSString *const RGX_DATE;

#pragma mark - User Definitions
extern NSString *const SESSION_TOKEN;
extern NSString *const URL_REFRESH_TOKEN;

#pragma mark - Button Constants
extern int const BORDER_RADIOUS;

#pragma mark - FormTypes and Validations
typedef NS_ENUM(NSUInteger, FormTypes)
{
    FormTypeUserName,
    FormTypeEmail,
    FormTypePassword,
    FormTypeNumbers,
    FormTypeDate,
    FormTypeZipCode,
    FormTypeAlphanumeric,
    FormPhone3,
    FormPhone4
};

typedef NS_ENUM(NSUInteger, FormPickerTypes)
{
    FormSingle,
    FormMultiple,
    FormState,
    FormCountry,
    FormDate,
    FormDay,
    FormMonth,
    FormYear
};

typedef NS_ENUM(NSUInteger, FormErrorMessage)
{
    FormErrorEmpty,
    FormErrorInvalid,
    FormMailValid,
    FormValid,
    FormPassword
};

typedef NS_ENUM(NSUInteger, ButtonType)
{
    ButtonTypeFacebook,
    ButtonTypeEmail,
    ButtonTypeNormal
};

typedef NS_ENUM(NSUInteger, ActionSheet)
{
    ActionSheetTakePicture,
    ActionSheetFromLibrary,
    ActionSheetCancel
};

typedef NS_ENUM(NSUInteger, PermissionType)
{
    PermissionTypeCamera,
    PermissionTypeLibrary,
    PermissionTypeGps
};

typedef NS_ENUM(NSUInteger, AnimationType)
{
    AnimationFromRight,
    AnimationFromLeft,
    AnimationFromBottom
};

typedef NS_ENUM(NSUInteger, MenuOption)
{
    MenuOption_MyKIA,
    MenuOption_MyProfile,
    MenuOption_KIA_Experience,
    MenuOption_About,
    MenuOption_Terms,
    MenuOption_Privacy
};


NS_ASSUME_NONNULL_END

@end

//
//  LoansSavingFoundFacade.m
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//
//  Migrado a Fondo V2 (cpl-colaborapp-fondo-exp-api → cpl-colaborapp-fondo-proc-api) siguiendo
//  el mismo patrón ya usado en PayrollsWSFacade.m para Nómina V2: URL_MAINV2 + path por
//  Firebase Remote Config (Endpoints_V2 > clb-fondo) con fallback hardcodeado, más el header
//  X-Coppel-Version: v2 que fondo-router.js (EXP) usa para decidir si enruta al monolito
//  (header ausente) o al BIZ nuevo (header presente). El campo "opcion" YA NO SE MANDA: el BIZ
//  nuevo decide la operación por la ruta, no por ese campo (confirmado en FondoController.java /
//  EntradaParams — el campo llega pero no se lee).

#import "LoansSavingFoundFacade.h"
#import "ConfiguracionEndPointsStatic.h"

// URL base fallback — se usa si Firebase Remote Config aún no ha poblado UserDefaults/URL_MAINV2.
// Es el hostname interno de Apigee (bypassa Akamai) — el mismo que documenta el despliegue de
// cpl-colaborapp-fondo-exp-api en ambiente cpl-dev-ext, BasePath /colaborapp/savings-fund/api.
static NSString *const URL_FONDO_BASE_FALLBACK = @"https://dev-apigee.coppel.space/colaborapp/savings-fund/api";

// Paths fallback — uno por cada ruta que expone cpl-colaborapp-fondo-exp-api. Coinciden 1:1 con
// las claves de PATH_TO_OPCION en fondo-router.js.
static NSString *const PATH_SAVINGS_MARGINS_FALLBACK          = @"/savings-margins";
static NSString *const PATH_WITHDRAWAL_INFO_FALLBACK          = @"/withdrawal/info";
static NSString *const PATH_WITHDRAWAL_SAVE_FALLBACK          = @"/withdrawal/save";
static NSString *const PATH_DEPOSIT_PENDING_FALLBACK          = @"/deposit/pending";
static NSString *const PATH_PAYMENT_FORMAT_FALLBACK           = @"/payment-format";
static NSString *const PATH_DEPOSIT_SAVE_FALLBACK             = @"/deposit/save";
static NSString *const PATH_ADDITIONAL_SAVINGS_INFO_FALLBACK  = @"/additional-savings/info";
static NSString *const PATH_ADDITIONAL_SAVINGS_SAVE_FALLBACK  = @"/additional-savings/save";
static NSString *const PATH_MOVIMIENTOS_FALLBACK              = @"/movimientos";

static BOOL isValidFondoPath(NSString *path) {
    if (!path || path.length == 0) return NO;
    if ([path containsString:@"://"]) return NO;
    return [path hasPrefix:@"/"];
}

static NSString *buildFondoURL(NSString *udPathKey, NSString *pathFallback) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *rawPath = [ud stringForKey:udPathKey];

    NSString *base = (URL_MAINV2 && URL_MAINV2.length > 0) ? URL_MAINV2 : URL_FONDO_BASE_FALLBACK;

    NSString *path;
    if (!isValidFondoPath(rawPath)) {
        path = pathFallback;
    } else {
        path = [rawPath stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
    }
    return [NSString stringWithFormat:@"%@%@", base, path ?: pathFallback];
}

static NSString *fondoApiVersion(void) {
    return (VERSION_FONDO && VERSION_FONDO.length > 0) ? VERSION_FONDO : @"v2";
}

static NSMutableURLRequest *fondoRequestWithURL(NSString *urlString) {
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    // Header que fondo-router.js usa para enrutar al BIZ nuevo en vez del monolito.
    [request setValue:fondoApiVersion() forHTTPHeaderField:@"X-Coppel-Version"];
    // Nota: Authorization y X-Coppel-TransactionId los agrega WSCaller centralmente.
    return request;
}

@implementation LoansSavingFoundFacade

//CODIGO PARA LLAMAR AL SERVICIO DE FONDO DE AHORRO

+ (void)savingFundWithEmployeeNumber:(NSString *)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSString *urlString = buildFondoURL(@"ENDPOINT_FONDO_SAVINGS_MARGINS", PATH_SAVINGS_MARGINS_FALLBACK);
    NSMutableURLRequest *request = fondoRequestWithURL(urlString);

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];

    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE RETIRO DE FONDO DE AHORRO
// service/keyService trae la "opcion" clásica: "2"=consulta, "3"=guardar retiro, "4"=abonos pendientes.
// Cada una ahora pega a su propia ruta en vez de compartir ENDPOINT_WITHDRAWSAVINGS.

+ (void)withdrawConsult:(NSString *)number service:(NSString *)keyService margenCredito:(NSString *)margencredito ahorroAdicional:(NSString *)ahorro successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    @try {
        NSInteger opcion = [keyService integerValue];
        NSString *urlString;
        switch (opcion) {
            case 3:
                urlString = buildFondoURL(@"ENDPOINT_FONDO_WITHDRAWAL_SAVE", PATH_WITHDRAWAL_SAVE_FALLBACK);
                break;
            case 4:
                urlString = buildFondoURL(@"ENDPOINT_FONDO_DEPOSIT_PENDING", PATH_DEPOSIT_PENDING_FALLBACK);
                break;
            default: // 2 — consulta elegibilidad/info de retiro
                urlString = buildFondoURL(@"ENDPOINT_FONDO_WITHDRAWAL_INFO", PATH_WITHDRAWAL_INFO_FALLBACK);
                break;
        }
        NSMutableURLRequest *request = fondoRequestWithURL(urlString);

        NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
        [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];

        if (margencredito != nil) {
            margencredito = [margencredito stringByReplacingOccurrencesOfString:@"$" withString:@""];
            margencredito = [margencredito stringByReplacingOccurrencesOfString:@"," withString:@""];
            [RequestDict setObject:[NSNumber numberWithDouble:[margencredito doubleValue]] forKey:@"imp_margencredito"];
        }

        if (ahorro != nil) {
            ahorro = [ahorro stringByReplacingOccurrencesOfString:@"$" withString:@""];
            ahorro = [ahorro stringByReplacingOccurrencesOfString:@"," withString:@""];
            [RequestDict setObject:[NSNumber numberWithDouble:[ahorro doubleValue]] forKey:@"imp_ahorroadicional"];
        }
        if([NSJSONSerialization isValidJSONObject:RequestDict])
        {
            NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
            [request setHTTPBody:httpBodyData];
        }

        [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    } @catch (NSException *exception) {
        //NSLog(@"%@",[exception reason]);
    }
}

// Sin llamadores en el resto de la app (código muerto ya en el monolito) — se deja consistente
// con withdrawConsult por si algún flujo lo retoma.
+ (void)withdrawOtpConsult:(NSString *)number service:(NSString *)keyService  successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSInteger opcion = [keyService integerValue];
    NSString *urlString;
    switch (opcion) {
        case 3:
            urlString = buildFondoURL(@"ENDPOINT_FONDO_WITHDRAWAL_SAVE", PATH_WITHDRAWAL_SAVE_FALLBACK);
            break;
        case 4:
            urlString = buildFondoURL(@"ENDPOINT_FONDO_DEPOSIT_PENDING", PATH_DEPOSIT_PENDING_FALLBACK);
            break;
        default:
            urlString = buildFondoURL(@"ENDPOINT_FONDO_WITHDRAWAL_INFO", PATH_WITHDRAWAL_INFO_FALLBACK);
            break;
    }
    NSMutableURLRequest *request = fondoRequestWithURL(urlString);

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];

    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE PAGOS
// Único llamador (PayViewController.sendPay) siempre manda service=@"6" → guardar abono al fondo.

+ (void)sendPayment:(NSString *)number service:(NSString *)keyService fondoTrabajador:(NSString *)fondo ahorroAdicional:(NSString *)ahorro cuentaCorriente:(NSString *)cuenta claveRetiro:(NSString *)clave traspaso:(NSString *)traspaso successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSString *urlString = buildFondoURL(@"ENDPOINT_FONDO_DEPOSIT_SAVE", PATH_DEPOSIT_SAVE_FALLBACK);
    NSMutableURLRequest *request = fondoRequestWithURL(urlString);

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[clave intValue]]  forKey:@"clv_retiro"];
    [RequestDict setObject:[NSNumber numberWithInteger:[traspaso intValue]]  forKey:@"idu_traspaso"];

    if (fondo != nil) {
        fondo = [fondo stringByReplacingOccurrencesOfString:@"$" withString:@""];
        fondo = [fondo stringByReplacingOccurrencesOfString:@"," withString:@""];
        [RequestDict setObject:[NSNumber numberWithDouble:[fondo doubleValue]] forKey:@"imp_fondoempleado"];
    }

    if (ahorro != nil) {
        ahorro = [ahorro stringByReplacingOccurrencesOfString:@"$" withString:@""];
        ahorro = [ahorro stringByReplacingOccurrencesOfString:@"," withString:@""];
        [RequestDict setObject:[NSNumber numberWithDouble:[ahorro doubleValue]] forKey:@"imp_ahorroadicional"];
    }

    if (cuenta != nil) {
        cuenta = [cuenta stringByReplacingOccurrencesOfString:@"$" withString:@""];
        cuenta = [cuenta stringByReplacingOccurrencesOfString:@"," withString:@""];
        [RequestDict setObject:[NSNumber numberWithDouble:[cuenta doubleValue]] forKey:@"imp_cuentacorriente"];
    }

    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

// Único llamador (PayViewController.checkPayments) siempre manda option=@"5" → formas de pago.
+ (void)checkPaymentsMethod:(NSString *)number service:(NSString *)keyService option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    @try{
        NSString *urlString = buildFondoURL(@"ENDPOINT_FONDO_PAYMENT_FORMAT", PATH_PAYMENT_FORMAT_FALLBACK);
        NSMutableURLRequest *request = fondoRequestWithURL(urlString);

        NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
        [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];
        [RequestDict setObject:[NSNumber numberWithInteger:[keyService intValue]] forKey:@"clv_abonar"];

        if([NSJSONSerialization isValidJSONObject:RequestDict])
        {
            NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
            [request setHTTPBody:httpBodyData];
        }

        [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    }
    @catch(NSException *e)
    {

    }

}

// option="7" → consulta cuota de ahorro adicional; option="8" → guarda/aplica cuota (trae "ahorro").
+ (void)savingsConsultAndSave:(NSString *)number option:(NSString *)option ahorroAdicional:(NSString *)ahorro successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSInteger opcion = [option integerValue];
    NSString *urlString = (opcion == 8)
        ? buildFondoURL(@"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_SAVE", PATH_ADDITIONAL_SAVINGS_SAVE_FALLBACK)
        : buildFondoURL(@"ENDPOINT_FONDO_ADDITIONAL_SAVINGS_INFO", PATH_ADDITIONAL_SAVINGS_INFO_FALLBACK);
    NSMutableURLRequest *request = fondoRequestWithURL(urlString);

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];

    if (ahorro != nil) {
        ahorro = [ahorro stringByReplacingOccurrencesOfString:@"$" withString:@""];
        ahorro = [ahorro stringByReplacingOccurrencesOfString:@"," withString:@""];
        [RequestDict setObject:[NSNumber numberWithInteger:[ahorro intValue]] forKey:@"imp_cuotaahorro"];
    }

    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE MIS MOVIMIENTOS
// Ruta standalone: en el monolito ya vivía fuera del dispatcher por "opcion" (propio endpoint),
// y en el BIZ nuevo sigue siendo standalone (fondo-router.js: STANDALONE_LEGACY_PATH).

+ (void)myMovementsService:(NSString *)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSString *urlString = buildFondoURL(@"ENDPOINT_FONDO_MOVIMIENTOS_V2", PATH_MOVIMIENTOS_FALLBACK);
    NSMutableURLRequest *request = fondoRequestWithURL(urlString);

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[number integerValue]] forKey:@"num_empleado"];

    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end

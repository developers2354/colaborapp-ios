//
//  PayrollsWSFacade.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PayrollsWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
// URL base fallback — se usa si Firebase Remote Config aún no ha poblado UserDefaults["URL_MAIN_V2"].
// En producción Firebase provee la URL real vía Endpoints_V2 (la misma que Android usa desde URL_MAINV2).
static NSString *const URL_BIZ_BASE_FALLBACK = @"https://dev-apigee.coppel.space/colaborapp/payroll/api";

// Paths fallback de cada endpoint — se usan si Firebase no ha poblado las claves en UserDefaults.
// Equivalen a las constantes de ServicesConstants en Android.
static NSString *const PATH_AVAILABLE_FALLBACK = @"/payroll-receipts/available";
static NSString *const PATH_DATES_FALLBACK     = @"/payroll-receipts/dates";
static NSString *const PATH_DETAIL_FALLBACK    = @"/payroll-receipts/detail";

static BOOL isValidNominaPath(NSString *path) {
    if (!path || path.length == 0) return NO;
    if ([path containsString:@"://"]) return NO;
    return [path hasPrefix:@"/"];
}

static NSString *buildNominaURL(NSString *udPathKey, NSString *pathFallback) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *rawPath = [ud stringForKey:udPathKey];

    NSString *base = (URL_MAINV2 && URL_MAINV2.length > 0) ? URL_MAINV2 : URL_BIZ_BASE_FALLBACK;

    NSString *path;
    if (!isValidNominaPath(rawPath)) {
        path = pathFallback;
    } else {
        path = [rawPath stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
    }
    return [NSString stringWithFormat:@"%@%@", base, path ?: pathFallback];
}

static NSString *nominaApiVersion(void) {
    return (VERSION_NOMINA && VERSION_NOMINA.length > 0) ? VERSION_NOMINA : @"v2";
}

@implementation PayrollsWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE COMPROBANTE DE NOMINA

+(void) payrollUserList:(UserVO*)data request:(NSString *)requestNumber type:(NSString *)type successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    int opcionInt = [requestNumber intValue];
    NSString *urlString = @"";
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];

    if (opcionInt == 4) {
        // 2.1 — Endpoint /available: tipos de comprobante habilitados para el empleado.
        // URL = URL_MAIN_V2 (Firebase) + ENDPOINT_NOMINA_AVAILABLE (Firebase), con fallback si no hay config.
        urlString = buildNominaURL(@"ENDPOINT_NOMINA_AVAILABLE", PATH_AVAILABLE_FALLBACK);
        // 2.3 — num_empleado como long (no int) para soportar números de empleado grandes.
        [RequestDict setObject:[NSNumber numberWithLong:data.cliente] forKey:@"num_empleado"];

    } else if (opcionInt == 3) {
        // 2.1 — Endpoint /dates: fechas disponibles para un tipo de comprobante.
        urlString = buildNominaURL(@"ENDPOINT_NOMINA_DATES", PATH_DATES_FALLBACK);
        // 2.3 — num_empleado como long.
        [RequestDict setObject:[NSNumber numberWithLong:data.cliente] forKey:@"num_empleado"];

        if (type != nil) {
            NSNumber *tipo_consta = [NSNumber numberWithLongLong:[type intValue]];
            [RequestDict setObject:tipo_consta forKey:@"tipo_Constancia"];
        }

    } else {
        // 2.1 — Endpoint /detail: fallback genérico (detalle por tipo).
        urlString = buildNominaURL(@"ENDPOINT_NOMINA_DETAIL", PATH_DETAIL_FALLBACK);
        // 2.3 — num_empleado como long.
        [RequestDict setObject:[NSNumber numberWithLong:data.cliente] forKey:@"num_empleado"];
        // 3.1 — Campo "opcion" ELIMINADO del body (no lo espera el BIZ v2; usar opcionEnvio en nominaDetailForDate).

        if (type != nil) {
            NSNumber *tipo_consta = [NSNumber numberWithLongLong:[type intValue]];
            [RequestDict setObject:tipo_consta forKey:@"tipo_Constancia"];
        }
    }

    NSURL *url = [NSURL URLWithString:urlString];
    printf("PayrollsWSFacade payrollUserList → %s\n", [urlString UTF8String]);

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    // 2.2 — X-Coppel-Version dinámico desde Firebase (VERSION_NOMINA en UserDefaults).
    // Fallback: "v2" si Firebase aún no pobló la clave (primera ejecución sin config).
    // Se usa setValue para evitar duplicados (WSCaller usa addValue para otros headers).
    // [request setValue:nominaApiVersion() forHTTPHeaderField:@"X-Coppel-Version"];
    // Nota: X-Coppel-TransactionId lo agrega WSCaller centralmente ("Colaborapp-IOs")
    NSString *version = [FirebaseRC apiVersionForModule:@"clb-nomina"];

    if ([NSJSONSerialization isValidJSONObject:RequestDict]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
        [request addValue:version forHTTPHeaderField:@"X-Coppel-Version"];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DETALLE DE NOMINA

+(void) nominaDetailForDate:(UserPayrollRequest*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    // 2.1 — URL dinámica desde Firebase Remote Config con fallback a hardcoded.
    NSString *urlString = buildNominaURL(@"ENDPOINT_NOMINA_DETAIL", PATH_DETAIL_FALLBACK);
    NSURL *url = [NSURL URLWithString:urlString];
    printf("PayrollsWSFacade nominaDetailForDate → %s\n", [urlString UTF8String]);

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    // 2.2 — X-Coppel-Version dinámico desde Firebase (VERSION_NOMINA en UserDefaults).
    // Fallback: "v2" si Firebase aún no pobló la clave.
    // Se usa setValue para evitar duplicados (WSCaller usa addValue para otros headers).
    [request setValue:nominaApiVersion() forHTTPHeaderField:@"X-Coppel-Version"];
    // Nota: X-Coppel-TransactionId lo agrega WSCaller centralmente ("Colaborapp-IOs")

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    // 2.4 — num_empleado como long usando longLongValue (no intValue) para evitar truncamiento
    // en números de empleado grandes. El OAS define el campo como integer (long).
    [RequestDict setObject:@([data.num_empleado longLongValue]) forKey:@"num_empleado"];
    [RequestDict setObject:data.tipo_Constancia forKey:@"tipo_Constancia"];
    [RequestDict setObject:data.fecha forKey:@"fecha"];
    // opcionEnvio: "0"=vista en pantalla, "1"=descarga PDF, "2"=envío por correo
    [RequestDict setObject:data.opcionEnvio forKey:@"opcionEnvio"];
    [RequestDict setObject:data.correo forKey:@"correo"];
    // datos: objeto extra (requerido por el schema aunque esté vacío — enviar {} si no hay datos)
    [RequestDict setObject:data.datos forKey:@"datos"];
    // NOTA: El campo "opcion" (viejo) fue eliminado del schema — NO incluir.

    if ([NSJSONSerialization isValidJSONObject:RequestDict]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end

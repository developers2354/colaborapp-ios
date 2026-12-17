//
//  WorkerHolidayWS.m
//  KokoTemplate
//
//  Created by Sergio on 7/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkerHolidayWS.h"
#import "ConfiguracionEndPointsStatic.h"
#import "WorkerHolidayDatesVO.h"
@implementation WorkerHolidayWS

#pragma mark - Sesión vencida

// Evita mostrar varias alertas cuando fallan varias peticiones a la vez con el token vencido.
static BOOL sHandlingExpiredSession = NO;

+ (void)executeHolidaysRequest:(NSMutableURLRequest *)request successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [WSCaller executeServiceWithRequest:request successBlock:^(id data) {
        if ([self isExpiredSessionResponse:data]) {
            [self handleExpiredSession];
            return;
        }
        if (onSuccess) onSuccess(data);
    } errorBlock:^(id error) {
        if ([self isExpiredSessionError:error]) {
            [self handleExpiredSession];
            return;
        }
        if (onError) onError(error);
    }];
}

// Servicios legacy (Apigee): meta.status == ERROR con data.response.errorCode == -6.
+ (BOOL)isExpiredSessionResponse:(id)data {
    if (![data isKindOfClass:[NSDictionary class]]) return NO;
    id dataNode = [(NSDictionary *)data objectForKey:@"data"];
    id response = [dataNode isKindOfClass:[NSDictionary class]] ? [(NSDictionary *)dataNode objectForKey:@"response"] : nil;
    if (![response isKindOfClass:[NSDictionary class]]) return NO;
    id errorCode = [(NSDictionary *)response objectForKey:@"errorCode"];
    if (!errorCode || errorCode == [NSNull null]) return NO;
    return [[NSString stringWithFormat:@"%@", errorCode] isEqualToString:@"-6"];
}

// Servicios nuevos (CloudHub): responden HTTP 401 cuando el token ya no es válido.
+ (BOOL)isExpiredSessionError:(id)error {
    if (![error isKindOfClass:[NSError class]]) return NO;
    NSDictionary *info = [(NSError *)error userInfo];
    id httpResponse = info[AFNetworkingOperationFailingURLResponseErrorKey];
    if ([httpResponse isKindOfClass:[NSHTTPURLResponse class]] && [(NSHTTPURLResponse *)httpResponse statusCode] == 401) {
        return YES;
    }
    return [self isExpiredSessionResponse:info[@"ResponseBody"]];
}

// Muestra "La sesión ha expirado" y, al aceptar, cierra la sesión y manda al login (LogOutHelper).
+ (void)handleExpiredSession {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (sHandlingExpiredSession) return;
        UIViewController *root = [UIApplication sharedApplication].delegate.window.rootViewController;
        UINavigationController *frontNav = nil;
        if ([root isKindOfClass:[SWRevealViewController class]]) {
            UIViewController *front = [(SWRevealViewController *)root frontViewController];
            if ([front isKindOfClass:[UINavigationController class]]) frontNav = (UINavigationController *)front;
        }
        if (!root || !frontNav) return;
        sHandlingExpiredSession = YES;

        UIViewController *top = root;
        while (top.presentedViewController) top = top.presentedViewController;

        AlertViewController *alert = [Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"La sesión ha expirado" titleButton:@"Aceptar" setAcceptBlock:^{
            // Esperar a que la alerta termine de cerrarse y quitar cualquier modal abierto antes de ir al login.
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                void (^goToLogin)(void) = ^{
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:frontNav];
                    sHandlingExpiredSession = NO;
                };
                if (root.presentedViewController) {
                    [root dismissViewControllerAnimated:NO completion:goToLogin];
                } else {
                    goToLogin();
                }
            });
        } btnCancel:NO andSetCancel:nil errorCode:@"-6" whitFontSize:0];
        [top presentViewController:alert animated:YES completion:nil];
    });
}

//CODIGO PARA LLAMAR AL SERVICIO DE VACACIONES COLABORADOR

+ (void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableArray*)dates successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    // Mirror Android: use ENDPOINT_HOLIDAYS as full URL if set by Firebase RC,
    // or fall back to URL_MAIN + local path (same as Android's GET_HOLIDAYS_LOCAL).
    NSString *urlFirebase;
    if (ENDPOINT_HOLIDAYS.length > 0 && [ENDPOINT_HOLIDAYS hasPrefix:@"http"]) {
        urlFirebase = ENDPOINT_HOLIDAYS;
    } else {
        NSString *path = ENDPOINT_HOLIDAYS.length > 0 ? ENDPOINT_HOLIDAYS : @"v1/vacaciones/consulta";
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, path];
    }

    NSURL *url = [NSURL URLWithString:urlFirebase];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]] forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];

    if (managerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[managerNumber intValue]] forKey:@"num_gerente"];
    }
    if (replacementNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[replacementNumber intValue]] forKey:@"num_suplente"];
    }
    // idu_folio usa longLongValue para soportar valores grandes (Android: long)
    if (folioID != nil) {
        [RequestDict setObject:[NSNumber numberWithLongLong:[folioID longLongValue]] forKey:@"idu_folio"];
    }
    if (dates.count != 0) {
        [RequestDict setObject:dates forKey:@"periodos"];
    }
    if (substituteNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[substituteNumber intValue]] forKey:@"num_suplente"];
    }

    if ([NSJSONSerialization isValidJSONObject:RequestDict]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getHolidaysSummaryWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *personId      = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"]      ?: @"";
    NSString *assignmentId  = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"]  ?: @"";
    NSString *legalEntityId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_LEGAL_ENTITY_ID"]?: @"";

    // URL de fallback QA con credenciales de prueba (igual que Android)
    static NSString *const kFallbackQAUrl = @"https://qa-xapi-vacaciones-v2-ik7c8u.ntmv5b.usa-e1.cloudhub.io/api/v1/employee/vacations/summary?assignmentId=300000031962601&personId=300000031962562&legalEntityId=300000002909032";

    NSString *urlString;
    if (personId.length > 0 && assignmentId.length > 0 && legalEntityId.length > 0) {
        urlString = [NSString stringWithFormat:@"%@?assignmentId=%@&personId=%@&legalEntityId=%@",
                     ENDPOINT_HOLIDAYS_SUMMARY, assignmentId, personId, legalEntityId];
    } else {
        // Sin credenciales guardadas: usar fallback QA (igual que Android)
        urlString = kFallbackQAUrl;
    }

    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)createVacationWithDates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *personId      = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"]      ?: @"";
    NSString *assignmentId  = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"]  ?: @"";
    NSString *legalEntityId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_LEGAL_ENTITY_ID"]?: @"";
    // Datos opcionales para notificaciones: managerId del gerente del trabajador (viene del GET /employee)
    // y employeeName tomado del usuario logueado.
    NSString *managerId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_EMPLOYEE_MANAGER_ID"] ?: @"";
    UserVO *user = [SimplePersistance GetUserInfo];
    NSString *employeeName = user.nombreColaborador ?: user.nombre ?: @"";
    [self createVacationForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId
                              dates:dates absenceTypeId:absenceTypeId comments:nil
                          managerId:managerId employeeName:employeeName
                       successBlock:onSuccess errorBlock:onError];
}

+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId comments:(NSString *)comments successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [self createVacationForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId
                              dates:dates absenceTypeId:absenceTypeId comments:comments
                          managerId:nil employeeName:nil
                       successBlock:onSuccess errorBlock:onError];
}

+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId comments:(NSString *)comments managerId:(NSString *)managerId employeeName:(NSString *)employeeName successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [self createVacationForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId
                              dates:dates absenceTypeId:absenceTypeId comments:comments
                          managerId:managerId employeeName:employeeName
                        managerName:nil createdBy:nil
                       successBlock:onSuccess errorBlock:onError];
}

+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId comments:(NSString *)comments managerId:(NSString *)managerId employeeName:(NSString *)employeeName managerName:(NSString *)managerName createdBy:(NSString *)createdBy successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *typeId = (absenceTypeId && absenceTypeId.length > 0) ? absenceTypeId : HOLIDAYS_ABSENCE_TYPE_ID;

    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_CREATE];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    [body setObject:personId      forKey:@"personId"];
    [body setObject:assignmentId  forKey:@"assignmentId"];
    [body setObject:typeId        forKey:@"absenceTypeId"];
    [body setObject:legalEntityId forKey:@"legalEntityId"];
    if (comments.length > 0) [body setObject:comments forKey:@"comments"];
    // Opcionales para notificaciones (managerId + employeeName). Empleado envía solo estos dos.
    if (managerId.length > 0)    [body setObject:managerId    forKey:@"managerId"];
    if (employeeName.length > 0) [body setObject:employeeName forKey:@"employeeName"];
    // Flujo gerente: managerName + createdBy=="MANAGER" hace que Oracle autorice de inmediato.
    if (managerName.length > 0)  [body setObject:managerName  forKey:@"managerName"];
    if (createdBy.length > 0)    [body setObject:createdBy    forKey:@"createdBy"];
    [body setObject:dates         forKey:@"dates"];

    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

// PATCH /vacations — Editar periodos de una ausencia (OAS v2)
+ (void)editVacationWithAbsenceId:(long long)absenceId personId:(NSString *)personId dates:(NSArray *)dates comments:(NSString *)comments successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [self editVacationWithAbsenceId:absenceId personId:personId dates:dates comments:comments
                          managerId:nil managerName:nil createdBy:nil
                       successBlock:onSuccess errorBlock:onError];
}

+ (void)editVacationWithAbsenceId:(long long)absenceId personId:(NSString *)personId dates:(NSArray *)dates comments:(NSString *)comments managerId:(NSString *)managerId managerName:(NSString *)managerName createdBy:(NSString *)createdBy successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_CREATE];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"PATCH"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    [body setObject:[NSString stringWithFormat:@"%lld", absenceId] forKey:@"absenceId"];
    if (personId.length > 0) [body setObject:personId forKey:@"personId"];
    if (comments.length > 0) [body setObject:comments forKey:@"comments"];
    // Flujo gerente (autoriza en automático). Empleado los deja en nil.
    if (managerId.length > 0)   [body setObject:managerId   forKey:@"managerId"];
    if (managerName.length > 0) [body setObject:managerName forKey:@"managerName"];
    if (createdBy.length > 0)   [body setObject:createdBy   forKey:@"createdBy"];
    if (dates) [body setObject:dates forKey:@"dates"];

    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getVacationTypesWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *personId      = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"]      ?: @"";
    NSString *assignmentId  = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"]  ?: @"";
    NSString *legalEntityId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_LEGAL_ENTITY_ID"]?: @"";
    [self getVacationTypesForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId successBlock:onSuccess errorBlock:onError];
}

+ (void)getVacationTypesForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    personId      = personId      ?: @"";
    assignmentId  = assignmentId  ?: @"";
    legalEntityId = legalEntityId ?: @"";

    static NSString *const kFallbackQAUrl = @"https://qa-xapi-vacaciones-v2-ik7c8u.ntmv5b.usa-e1.cloudhub.io/api/v1/vacations/types?personId=300000031962562&assignmentId=300000031962601&legalEntityId=300000002909032";

    NSString *urlString;
    if (personId.length > 0 && assignmentId.length > 0 && legalEntityId.length > 0) {
        urlString = [NSString stringWithFormat:@"%@?personId=%@&assignmentId=%@&legalEntityId=%@",
                     ENDPOINT_HOLIDAYS_TYPES, personId, assignmentId, legalEntityId];
    } else {
        urlString = kFallbackQAUrl;
    }

    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)cancelVacationsWithAbsenceIds:(NSArray<NSNumber *> *)absenceIds personId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_CANCEL];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    id body;
    if (absenceIds.count == 1) {
        body = @{
            @"personId":       personId,
            @"absenceId":      [NSString stringWithFormat:@"%@", absenceIds[0]],
            @"des_comentario": @""
        };
    } else {
        NSMutableArray *batch = [[NSMutableArray alloc] init];
        for (NSNumber *aid in absenceIds) {
            [batch addObject:@{
                @"personId":       personId,
                @"absenceId":      [NSString stringWithFormat:@"%@", aid],
                @"des_comentario": @""
            }];
        }
        body = batch;
    }

    if ([NSJSONSerialization isValidJSONObject:body]) {
        [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:nil]];
    }
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getHolidayDetailsWithAbsenceId:(long long)absenceId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *personId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    NSString *urlString = [NSString stringWithFormat:@"%@?absenceId=%lld&personId=%@",
                           ENDPOINT_HOLIDAYS_DETAILS, absenceId, personId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)holidayBonus:(NSString *)employeNumber option:(NSString *)optionNumber selectedDate:(NSString *)selectedDate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    int type = [optionNumber intValue];

    // Mirror Android: use ENDPOINT_HOLIDAY_BONUS as full URL if set by Firebase RC,
    // or fall back to URL_MAIN + local path (same as Android's GET_HOLIDAY_BONUS_LOCAL).
    NSString *urlFirebase;
    if (ENDPOINT_HOLIDAY_BONUS.length > 0 && [ENDPOINT_HOLIDAY_BONUS hasPrefix:@"http"]) {
        urlFirebase = ENDPOINT_HOLIDAY_BONUS;
    } else {
        NSString *path = ENDPOINT_HOLIDAY_BONUS.length > 0 ? ENDPOINT_HOLIDAY_BONUS : @"v1/primavacacional/consulta";
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, path];
    }
    NSLog(@"[HolidayBonus] URL: %@", urlFirebase);

    NSURL *url = [NSURL URLWithString:urlFirebase];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];

    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO

    if (selectedDate != nil) {
        [RequestDict setObject:selectedDate forKey:@"fec_quincena"];
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [self executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}


#pragma mark - Tipos de vacaciones y fecha límite

+ (NSArray<NSDictionary *> *)vacationTypesFromResponse:(id)data {
    NSMutableArray *types = [NSMutableArray array];
    id dataNode = [data isKindOfClass:[NSDictionary class]] ? data[@"data"] : nil;
    if (!dataNode || dataNode == [NSNull null]) dataNode = data;
    id list = [dataNode isKindOfClass:[NSDictionary class]] ? dataNode[@"response"] : nil;
    if (![list isKindOfClass:[NSArray class]]) return types;
    for (id item in (NSArray *)list) {
        if (![item isKindOfClass:[NSDictionary class]]) continue;
        NSString *typeId   = [NSString stringWithFormat:@"%@", item[@"id"] ?: @""];
        NSString *typeName = [NSString stringWithFormat:@"%@", item[@"name"] ?: @""];
        id diasRaw = item[@"diasDisponibles"];
        double dias = (diasRaw && diasRaw != [NSNull null]) ? [diasRaw doubleValue] : 0;
        id limitRaw = item[@"fechaLimite"];
        NSString *limit = [limitRaw isKindOfClass:[NSString class]] && [self dateFromIsoDay:limitRaw] ? limitRaw : nil;
        if (typeId.length == 0) continue;
        NSMutableDictionary *type = [@{@"id": typeId, @"name": typeName, @"diasDisponibles": @(dias)} mutableCopy];
        if (limit) type[@"fechaLimite"] = limit;
        [types addObject:type];
    }
    return types;
}

+ (NSString *)vacationTypeDaysText:(NSDictionary *)type {
    double dias = [type[@"diasDisponibles"] doubleValue];
    NSString *days = (dias == (long)dias) ? [NSString stringWithFormat:@"%ld", (long)dias] : [NSString stringWithFormat:@"%.1f", dias];
    NSString *text = [NSString stringWithFormat:@"%@ días disponibles", days];
    NSString *limit = [self displayDateFromIsoDay:type[@"fechaLimite"]];
    return limit ? [NSString stringWithFormat:@"%@ · hasta el %@", text, limit] : text;
}

+ (NSString *)vacationLimitForTypeId:(NSString *)typeId inTypes:(NSArray<NSDictionary *> *)types {
    if (typeId.length > 0) {
        for (NSDictionary *type in types) {
            if ([type[@"id"] isEqualToString:typeId] && type[@"fechaLimite"]) return type[@"fechaLimite"];
        }
        return [self latestVacationLimitInTypes:types];
    }
    NSMutableArray *withDays = [NSMutableArray array];
    for (NSDictionary *type in types) {
        if ([type[@"diasDisponibles"] doubleValue] > 0) [withDays addObject:type];
    }
    return [self latestVacationLimitInTypes:withDays.count > 0 ? withDays : types];
}

+ (NSString *)latestVacationLimitInTypes:(NSArray<NSDictionary *> *)types {
    NSString *latest = nil;
    for (NSDictionary *type in types) {
        NSString *limit = type[@"fechaLimite"];
        if (limit && (!latest || [limit compare:latest] == NSOrderedDescending)) latest = limit;
    }
    return latest;
}

+ (NSDateFormatter *)isoDayFormatter {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd";
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.lenient = NO;
    return formatter;
}

+ (NSDate *)dateFromIsoDay:(NSString *)isoDay {
    if (![isoDay isKindOfClass:[NSString class]] || isoDay.length < 10) return nil;
    NSDate *date = [[self isoDayFormatter] dateFromString:[isoDay substringToIndex:10]];
    return date ? [[NSCalendar currentCalendar] startOfDayForDate:date] : nil;
}

+ (NSString *)isoDayFromDate:(NSDate *)date {
    return [[self isoDayFormatter] stringFromDate:date];
}

+ (NSString *)displayDateFromIsoDay:(NSString *)isoDay {
    NSDate *date = [self dateFromIsoDay:isoDay];
    if (!date) return nil;
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"dd/MM/yyyy";
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    return [formatter stringFromDate:date];
}

+ (NSString *)vacationLimitMessageForType:(NSDictionary *)type {
    NSString *name = type[@"name"] ?: @"";
    NSString *limit = type[@"fechaLimite"];
    NSString *display = [self displayDateFromIsoDay:limit] ?: @"";
    NSString *today = [self isoDayFromDate:[NSDate date]];
    if (limit && [limit compare:today] == NSOrderedAscending) {
        return [NSString stringWithFormat:@"Los días de %@ vencieron el %@ y ya no se pueden agendar. Elige otro tipo de vacaciones.", name, display];
    }
    return [NSString stringWithFormat:@"Los días de %@ solo se pueden usar hasta el %@. Quita las fechas posteriores o elige otro tipo de vacaciones.", name, display];
}

#pragma mark - Fechas reales de un periodo (calendarios de vacaciones)

// Normaliza un valor yyyy-MM-dd (puede traer hora) a yyyy-MM-dd; nil si no es una fecha válida.
+ (NSString *)isoDayFromValue:(id)value {
    if (![value isKindOfClass:[NSString class]]) return nil;
    NSString *trimmed = [(NSString *)value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (![self dateFromIsoDay:trimmed]) return nil;
    return [trimmed substringToIndex:10];
}

// Array de strings yyyy-MM-dd sin repetidos (ignora lo que no sea fecha válida).
+ (NSMutableArray<NSString *> *)isoDaysFromArray:(id)raw {
    NSMutableArray<NSString *> *out = [NSMutableArray array];
    if (![raw isKindOfClass:[NSArray class]]) return out;
    for (id item in (NSArray *)raw) {
        NSString *isoDay = [self isoDayFromValue:item];
        if (isoDay && ![out containsObject:isoDay]) [out addObject:isoDay];
    }
    return out;
}

+ (void)applyRealDatesFromPeriod:(id)period toDatesVO:(WorkerHolidayDatesVO *)datesVO {
    if (!datesVO || ![period isKindOfClass:[NSDictionary class]]) return;
    NSDictionary *dict = (NSDictionary *)period;

    // Detalle: desglose día por día (tiene prioridad porque trae la duración real de cada día).
    id daysRaw = dict[@"days"];
    if ([daysRaw isKindOfClass:[NSArray class]]) {
        NSMutableArray<NSString *> *detailDates = [NSMutableArray array];
        NSMutableArray<NSString *> *detailHalfDates = [NSMutableArray array];
        for (id dayRaw in (NSArray *)daysRaw) {
            if (![dayRaw isKindOfClass:[NSDictionary class]]) continue;
            NSDictionary *day = (NSDictionary *)dayRaw;
            NSString *isoDay = [self isoDayFromValue:day[@"AbsenceDate"] ?: day[@"absenceDate"]];
            if (!isoDay) continue;
            if (![detailDates containsObject:isoDay]) [detailDates addObject:isoDay];
            id durationRaw = day[@"Duration"] ?: day[@"duration"];
            double duration = ([durationRaw isKindOfClass:[NSNumber class]] || [durationRaw isKindOfClass:[NSString class]]) ? [durationRaw doubleValue] : 1;
            if (duration > 0 && duration < 1 && ![detailHalfDates containsObject:isoDay]) {
                [detailHalfDates addObject:isoDay];
            }
        }
        if (detailDates.count > 0) {
            datesVO.absenceDates = detailDates;
            datesVO.halfDayDates = detailHalfDates;
            return;
        }
    }

    // Resumen: absenceDates / halfDayDates. Si no vienen se deja el rango como antes.
    NSArray<NSString *> *absenceDates = [self isoDaysFromArray:dict[@"absenceDates"]];
    if (absenceDates.count > 0) datesVO.absenceDates = absenceDates;
    if ([dict[@"halfDayDates"] isKindOfClass:[NSArray class]]) {
        datesVO.halfDayDates = [self isoDaysFromArray:dict[@"halfDayDates"]];
    }
}

+ (NSDate *)dateFromPeriodString:(NSString *)raw {
    if (![raw isKindOfClass:[NSString class]]) return nil;
    NSString *value = [raw stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSRange timeRange = [value rangeOfString:@"T"];
    if (timeRange.location != NSNotFound) value = [value substringToIndex:timeRange.location];
    // Se toma el bloque con forma de fecha (descarta el nombre del día y la hora si vienen).
    NSArray *tokens = [value componentsSeparatedByCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@" ,"]];
    for (NSString *token in tokens) {
        NSArray *parts = [token componentsSeparatedByString:@"-"];
        if (parts.count != 3) continue;
        NSString *first = parts[0];
        NSString *last = parts[2];
        int year  = (first.length == 4) ? [first intValue] : [last intValue];
        int month = [parts[1] intValue];
        int day   = (first.length == 4) ? [last intValue] : [first intValue];
        if (year <= 0 || month <= 0 || day <= 0) continue;
        NSDate *date = [self dateFromIsoDay:[NSString stringWithFormat:@"%04d-%02d-%02d", year, month, day]];
        if (date) return date;
    }
    return nil;
}

+ (NSDateFormatter *)periodDayFormatterWithFormat:(NSString *)format {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = format;
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    return formatter;
}

+ (NSArray<NSString *> *)realDaysOfPeriod:(WorkerHolidayDatesVO *)datesVO format:(NSString *)format {
    NSMutableArray<NSString *> *out = [NSMutableArray array];
    if (!datesVO) return out;
    NSDateFormatter *formatter = [self periodDayFormatterWithFormat:format];
    NSArray<NSString *> *absenceDates = datesVO.absenceDates ?: @[];
    NSDate *start = [self dateFromPeriodString:datesVO.fec_ini];
    NSDate *end = [self dateFromPeriodString:datesVO.fec_fin];
    if (start && !end) end = start;
    if (!start) {
        // Sin rango válido: solo las fechas reales que vengan.
        for (NSString *isoDay in [absenceDates sortedArrayUsingSelector:@selector(compare:)]) {
            NSDate *date = [self dateFromIsoDay:isoDay];
            if (date) [out addObject:[formatter stringFromDate:date]];
        }
        return out;
    }
    if ([end compare:start] == NSOrderedAscending) end = start;

    // Ambas fechas están al inicio del día, así que el último día siempre entra en el recorrido.
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *cursor = start;
    int guard = 0;
    while (cursor && [cursor compare:end] != NSOrderedDescending && guard < 1000) {
        if (absenceDates.count == 0 || [absenceDates containsObject:[self isoDayFromDate:cursor]]) {
            [out addObject:[formatter stringFromDate:cursor]];
        }
        NSDate *next = [calendar dateByAddingUnit:NSCalendarUnitDay value:1 toDate:cursor options:0];
        cursor = next ? [calendar startOfDayForDate:next] : nil;
        guard++;
    }
    return out;
}

+ (NSArray<NSString *> *)halfDaysOfPeriod:(WorkerHolidayDatesVO *)datesVO format:(NSString *)format {
    NSMutableArray<NSString *> *out = [NSMutableArray array];
    if (!datesVO) return out;
    if (datesVO.halfDayDates.count > 0) {
        NSDateFormatter *formatter = [self periodDayFormatterWithFormat:format];
        for (NSString *isoDay in datesVO.halfDayDates) {
            NSDate *date = [self dateFromIsoDay:isoDay];
            if (date) [out addObject:[formatter stringFromDate:date]];
        }
        return out;
    }
    // Sin desglose: un periodo de un solo día con menos de 1 día es medio día.
    float numDays = [[NSString stringWithFormat:@"%@", datesVO.num_dias ?: @""] floatValue];
    if (numDays > 0 && numDays < 1) {
        NSArray<NSString *> *days = [self realDaysOfPeriod:datesVO format:format];
        if (days.count == 1) [out addObject:days.firstObject];
    }
    return out;
}

@end

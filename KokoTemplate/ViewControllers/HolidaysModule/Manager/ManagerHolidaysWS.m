//
//  ManagerHolidaysWS.m
//  KokoTemplate
//
//  Created by Sergio on 7/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation ManagerHolidaysWS

// RF27: nadie ve ni aprueba sus propias vacaciones desde las pantallas de gerente/suplente
// (igual que en la Web). Quita del equipo (data.response[]) al usuario en sesión.
+ (ResponseBlock)withoutSessionUser:(ResponseBlock)onSuccess {
    return ^(id data) {
        if (onSuccess) onSuccess([self removeSessionUserFromTeam:data]);
    };
}

+ (id)removeSessionUserFromTeam:(id)data {
    NSCharacterSet *spaces = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    NSString *storedPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    NSString *ownPersonId = [storedPersonId stringByTrimmingCharactersInSet:spaces];
    if (ownPersonId.length == 0 || ![data isKindOfClass:[NSDictionary class]]) return data;
    id dataNode = [(NSDictionary *)data objectForKey:@"data"];
    if (![dataNode isKindOfClass:[NSDictionary class]]) return data;
    id team = [(NSDictionary *)dataNode objectForKey:@"response"];
    if (![team isKindOfClass:[NSArray class]]) return data;

    NSMutableArray *filtered = [NSMutableArray array];
    for (id member in (NSArray *)team) {
        id personId = [member isKindOfClass:[NSDictionary class]] ? [(NSDictionary *)member objectForKey:@"personId"] : nil;
        BOOL isSessionUser = personId && personId != [NSNull null]
            && [[[NSString stringWithFormat:@"%@", personId] stringByTrimmingCharactersInSet:spaces] isEqualToString:ownPersonId];
        if (!isSessionUser) [filtered addObject:member];
    }
    NSMutableDictionary *newDataNode = [(NSDictionary *)dataNode mutableCopy];
    newDataNode[@"response"] = filtered;
    NSMutableDictionary *result = [(NSDictionary *)data mutableCopy];
    result[@"data"] = newDataNode;
    return result;
}

//CODIGO PARA LLAMAR AL SERVICIO DE VACACIONES GERENTE

+ (void)managerHolidayRejectAndAutorization:(NSString *)employeNumber option:(NSString *)optionNumber center:(NSString *)centersNumber managerNumber:(NSString *)managerNumber replacementNumber:(NSString *)replacementNumber status:(NSString *)status workerName:(NSString *)workerName iduAutorization:(NSString *)iduAutorization comments:(NSString *)comments dates:(NSMutableArray*)dates successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase;
    if (ENDPOINT_HOLIDAYS_GERENTES.length > 0 && [ENDPOINT_HOLIDAYS_GERENTES hasPrefix:@"http"]) {
        urlFirebase = ENDPOINT_HOLIDAYS_GERENTES;
    } else {
        NSString *path = ENDPOINT_HOLIDAYS_GERENTES.length > 0 ? ENDPOINT_HOLIDAYS_GERENTES : @"v1/vacaciones/consulta";
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, path];
    }
    NSURL *url = [NSURL URLWithString:urlFirebase];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (employeNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    }
    
    if (managerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[managerNumber intValue]] forKey:@"num_gerente"];
    }
    
    if (centersNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[centersNumber intValue]] forKey:@"num_centro"];
    }
    
    if (workerName != nil) {
        [RequestDict setObject:workerName forKey:@"nom_empleado"];
    }
    
    if (status != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[status intValue]] forKey:@"clv_estatus"];
    }
    
    if (iduAutorization != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[iduAutorization intValue]] forKey:@"idu_autorizo"];
    }
    
    if (dates.count != 0) {
        [RequestDict setObject:dates forKey:@"periodos"];
    }
    
    if (comments != nil) {
        if ([optionNumber isEqualToString:@"12"] || [optionNumber isEqualToString:@"14"]) {
            [RequestDict setObject:comments forKey:@"des_observaciones"];
        } else {
            [RequestDict setObject:comments forKey:@"des_comentario"];
        }
        
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE VACACIONES GERENTE CALENDARIO

+ (void)managerCalendar:(NSString *)employeNumber option:(NSString *)optionNumber query:(NSString *)queryNumber managerNumber:(NSString *)managerNumber center:(NSString *)centersNumber replacementNumber:(NSString *)replacementNumber startDate:(NSString *)startDate endDate:(NSString *)endDate workerName:(NSString *)workerName monthNumber:(NSString *)monthNumber yearNumber:(NSString *)yearNumber typeRequest:(NSString *)typeRequest successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_HOLIDAYS];
    
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (employeNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    }
    
    if (managerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[managerNumber intValue]] forKey:@"num_gerente"];
    }
    
    if (centersNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[centersNumber intValue]] forKey:@"num_centro"];
    }
    
    if (queryNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[queryNumber intValue]] forKey:@"num_empconsulta"];
    }
    
    if (startDate != nil) {
        [RequestDict setObject:startDate forKey:@"fec_ini"];
    }
    
    if (endDate != nil) {
        [RequestDict setObject:endDate forKey:@"fec_fin"];
    }
    
    if (workerName != nil) {
        [RequestDict setObject:workerName forKey:@"nom_empleado"];
    }
    
    if (monthNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[monthNumber intValue]] forKey:@"num_mes"];
    }
    
    if (yearNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[yearNumber intValue]] forKey:@"num_anio"];
    }
    
    if (typeRequest != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[typeRequest intValue]] forKey:@"tipo_consulta"];
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE VACACIONES GERENTE DIAS ADICIONALES

+ (void)managerAdditionalDays:(NSString *)employeNumber option:(NSString *)optionNumber managerNumber:(NSString *)managerNumber additionalDays:(NSString *)additionalDays comment:(NSString *)comment otherComment:(NSString *)otherComment successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_HOLIDAYS];
    NSURL *url = [NSURL URLWithString:urlFirebase];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (employeNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    }
    
    if (managerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[managerNumber intValue]] forKey:@"num_gerente"];
    }
    
    if (additionalDays != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[additionalDays intValue]] forKey:@"num_adicionales"];
    }
    
    if (comment != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[comment intValue]]  forKey:@"idu_motivo"];
    }
    
    if (otherComment != nil) {
        [RequestDict setObject:otherComment forKey:@"des_otromotivo"];
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)addHolidayBalance:(NSString *)personNumber assignmentNumber:(NSString *)assignmentNumber value:(NSString *)value personId:(NSString *)personId numGerente:(NSString *)numGerente iduMotivo:(NSInteger)iduMotivo desMotivo:(NSString *)desMotivo desOtroMotivo:(NSString *)desOtroMotivo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_BALANCE_ADD];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    if (personId.length > 0) [body setObject:personId forKey:@"personId"];
    [body setObject:personNumber forKey:@"personNumber"];
    [body setObject:assignmentNumber forKey:@"assignmentNumber"];
    [body setObject:@"Plan Vacaciones Dias Adicionales" forKey:@"planName"];
    [body setObject:value forKey:@"value"];
    if (numGerente.length > 0) [body setObject:numGerente forKey:@"numGerente"];
    if (iduMotivo > 0) [body setObject:@(iduMotivo) forKey:@"idu_motivo"];
    if (desMotivo.length > 0) [body setObject:desMotivo forKey:@"des_motivo"];
    // Solo enviar des_otromotivo cuando idu_motivo == 4 (Otro), igual que Android
    if (iduMotivo == 4 && desOtroMotivo.length > 0) [body setObject:desOtroMotivo forKey:@"des_otromotivo"];

    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:^(id error) {
        if ([ManagerHolidaysWS isAdditionalDaysDisabledError:error]) {
            // Se oculta la opcion en memoria; el mensaje del servidor lo muestra la pantalla que llamo.
            [ManagerHolidaysWS setAdditionalDaysEnabled:NO];
        }
        if (onError) onError(error);
    }];
}

+ (void)getDepartmentsWithPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@?assignmentId=%@&personId=%@", ENDPOINT_SUBSTITUTION_DEPARTMENTS, assignmentId, personId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getTeamDataWithManagerId:(NSString *)managerId departmentId:(NSString *)departmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString;
    if (departmentId == nil || departmentId.length == 0) {
        urlString = [NSString stringWithFormat:@"%@?managerId=%@", ENDPOINT_HOLIDAYS_TEAM_DATA, managerId];
    } else {
        urlString = [NSString stringWithFormat:@"%@?offset=0&departmentId=%@", ENDPOINT_HOLIDAYS_TEAM_DATA, departmentId];
    }
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:[self withoutSessionUser:onSuccess] errorBlock:onError];
}

// Calendario de vacaciones: GET /team/data?month=&year=&(managerId o departmentId)&query=
+ (void)getCalendarTeamDataWithMonth:(NSInteger)month year:(NSInteger)year managerId:(NSString *)managerId departmentId:(NSString *)departmentId query:(NSString *)query successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [self getTeamDataWithManagerId:managerId assignmentId:nil departmentId:departmentId month:month year:year query:query limit:0 successBlock:onSuccess errorBlock:onError];
}

// GET /team/data con filtros opcionales: departmentId (si no, managerId), month/year (> 0), query y limit (> 0).
// assignmentId (del managerId) hace que el bapi incluya las solicitudes escaladas al N+2 (RF27).
+ (void)getTeamDataWithManagerId:(NSString *)managerId assignmentId:(NSString *)assignmentId departmentId:(NSString *)departmentId month:(NSInteger)month year:(NSInteger)year query:(NSString *)query limit:(NSInteger)limit successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSMutableString *urlString = [NSMutableString stringWithFormat:@"%@?offset=0", ENDPOINT_HOLIDAYS_TEAM_DATA];
    if (limit > 0) {
        [urlString appendFormat:@"&limit=%ld", (long)limit];
    }
    if (month > 0 && year > 0) {
        [urlString appendFormat:@"&month=%02ld&year=%ld", (long)month, (long)year];
    }
    BOOL useManager = (departmentId == nil || departmentId.length == 0 || [departmentId isEqualToString:@"0"]);
    if (useManager) {
        [urlString appendFormat:@"&managerId=%@", managerId ?: @""];
        if (assignmentId.length > 0) {
            [urlString appendFormat:@"&assignmentId=%@", assignmentId];
        }
    } else {
        [urlString appendFormat:@"&departmentId=%@", departmentId];
    }
    NSString *trimmedQuery = [query stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    if (trimmedQuery.length > 0) {
        NSString *encoded = [trimmedQuery stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        [urlString appendFormat:@"&query=%@", encoded];
    }
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:[self withoutSessionUser:onSuccess] errorBlock:onError];
}

+ (void)searchWorkersWithPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId displayName:(NSString *)displayName successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *encodedName = [displayName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlString = [NSString stringWithFormat:@"%@?personId=%@&assignmentId=%@&displayName=%@", ENDPOINT_SUBSTITUTION_WORKERS_SEARCH, personId, assignmentId, encodedName];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:[self withoutSessionUser:onSuccess] errorBlock:onError];
}

+ (void)getCollaboratorSummaryWithAssignmentId:(NSString *)assignmentId personId:(NSString *)personId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId role:(NSString *)role successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@?assignmentId=%@&personId=%@&legalEntityId=%@&managerId=%@&role=%@", ENDPOINT_HOLIDAYS_SUMMARY, assignmentId, personId, legalEntityId, managerId, role];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

// Versión con mes/año para el detalle del colaborador en calendario (Android opcion 18)
+ (void)getCollaboratorSummaryWithAssignmentId:(NSString *)assignmentId personId:(NSString *)personId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId role:(NSString *)role month:(NSInteger)month year:(NSInteger)year successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSMutableString *urlString = [NSMutableString stringWithFormat:@"%@?assignmentId=%@&personId=%@&legalEntityId=%@&managerId=%@&role=%@", ENDPOINT_HOLIDAYS_SUMMARY, assignmentId, personId, legalEntityId, managerId, role];
    if (month > 0) {
        [urlString appendFormat:@"&month=%02ld", (long)month];
    }
    if (year > 0) {
        [urlString appendFormat:@"&year=%ld", (long)year];
    }
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

// assignmentId es el de Oracle del gerente (nunca un num_centro); departmentId es el num_centro elegido.
+ (void)searchSubstitutionWorkersWithDepartmentId:(NSString *)departmentId displayName:(NSString *)displayName personId:(NSString *)personId assignmentId:(NSString *)assignmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *base = ENDPOINT_SUBSTITUTION_WORKERS_SEARCH;
    NSString *urlString = [NSString stringWithFormat:@"%@?departmentId=%@&personId=%@&assignmentId=%@&displayName=%@",
                           base,
                           [departmentId stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]],
                           personId ?: @"",
                           assignmentId ?: @"",
                           [displayName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getEmployeePhotoWithPersonId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@?personId=%@", ENDPOINT_EMPLOYEE_PHOTO, personId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)vacationActionWithFolioId:(NSString *)folioId managerId:(NSString *)managerId action:(NSString *)action successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    [self vacationActionWithFolioId:folioId managerId:managerId employeePersonId:nil action:action comments:nil autorizo:nil successBlock:onSuccess errorBlock:onError];
}

// Versión completa según OAS: PATCH /vacations/action con absenceId, personId (manager), employeePersonId, action, comments, autorizo
+ (void)vacationActionWithFolioId:(NSString *)folioId managerId:(NSString *)managerId employeePersonId:(NSString *)employeePersonId action:(NSString *)action comments:(NSString *)comments autorizo:(NSString *)autorizo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_ACTION];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"PATCH"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    if (folioId.length > 0) [body setObject:folioId forKey:@"absenceId"];
    if (managerId.length > 0) [body setObject:managerId forKey:@"personId"];
    if (employeePersonId.length > 0) [body setObject:employeePersonId forKey:@"employeePersonId"];
    if (action.length > 0) [body setObject:action forKey:@"action"];
    if (comments.length > 0) [body setObject:comments forKey:@"comments"];
    if (autorizo.length > 0) [body setObject:autorizo forKey:@"autorizo"];
    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getCollaboratorPeriodsWithEmployeeNumber:(NSString *)employeeNumber managerNumber:(NSString *)managerNumber personId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlFirebase;
    if (ENDPOINT_HOLIDAYS_GERENTES.length > 0 && [ENDPOINT_HOLIDAYS_GERENTES hasPrefix:@"http"]) {
        urlFirebase = ENDPOINT_HOLIDAYS_GERENTES;
    } else {
        NSString *path = ENDPOINT_HOLIDAYS_GERENTES.length > 0 ? ENDPOINT_HOLIDAYS_GERENTES : @"v1/vacaciones/consulta";
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, path];
    }
    NSURL *url = [NSURL URLWithString:urlFirebase];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    [body setObject:@(8) forKey:@"opcion"];
    if (employeeNumber) [body setObject:@([employeeNumber integerValue]) forKey:@"num_empleado"];
    if (managerNumber) [body setObject:@([managerNumber integerValue]) forKey:@"num_gerente"];

    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getVacationReasonsWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSURL *url = [NSURL URLWithString:ENDPOINT_HOLIDAYS_CATALOG_REASONS];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getHolidayRoleForEmployee:(NSString *)numEmpleado successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@%@?includePhoto=false",
                           ENDPOINT_HOLIDAY_ROLE_EMPLOYEE, numEmpleado];
    NSURL *url = [NSURL URLWithString:urlString];

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    // Headers requeridos por el backend para notificaciones.
    NSString *firebaseToken = [SimplePersistance getTokenFirebase] ?: @"";
    if (firebaseToken.length > 0) {
        [request addValue:firebaseToken forHTTPHeaderField:@"x-firebase-token"];
    }
    [request addValue:@"IOS" forHTTPHeaderField:@"x-platform"];

    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)saveSubstitution:(NSString *)numEmpleado personId:(NSString *)personId nombrePersona:(NSString *)nombrePersona fechaAlta:(NSString *)fechaAlta fechaFin:(NSString *)fechaFin assignmentIdGerente:(NSString *)assignmentIdGerente personIdGerente:(NSString *)personIdGerente puesto:(NSString *)puesto successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {

    NSString *urlString = ENDPOINT_SUBSTITUTIONS;
    NSURL *url = [NSURL URLWithString:urlString];

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSMutableDictionary *body = [[NSMutableDictionary alloc] init];
    [body setObject:numEmpleado        forKey:@"numEmpleado"];
    [body setObject:personId ?: @""    forKey:@"personId"];
    [body setObject:nombrePersona      forKey:@"nombrePersona"];
    [body setObject:fechaAlta          forKey:@"fechaAlta"];
    [body setObject:fechaFin           forKey:@"fechaFin"];
    [body setObject:assignmentIdGerente forKey:@"assignmentIdGerente"];
    [body setObject:personIdGerente    forKey:@"personIdGerente"];
    [body setObject:puesto ?: @""      forKey:@"puesto"];

    if ([NSJSONSerialization isValidJSONObject:body]) {
        NSData *httpBodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [request setHTTPBody:httpBodyData];
    }

    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getCurrentSubstitutionForManagerPersonId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@/manager/%@", ENDPOINT_SUBSTITUTIONS, personId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)deleteSubstitutionWithId:(NSInteger)substitutionId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@/%ld", ENDPOINT_SUBSTITUTIONS, (long)substitutionId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"DELETE"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)updateSubstitutionExpirationWithId:(NSInteger)substitutionId endDate:(NSString *)endDate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@/%ld", ENDPOINT_SUBSTITUTIONS, (long)substitutionId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"PATCH"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSDictionary *body = @{@"fecha_fin": endDate, @"status": @YES};
    if ([NSJSONSerialization isValidJSONObject:body]) {
        [request setHTTPBody:[NSJSONSerialization dataWithJSONObject:body options:0 error:nil]];
    }
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)getHolidayDetailsForManagerWithAbsenceId:(long long)absenceId personId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlString = [NSString stringWithFormat:@"%@?absenceId=%lld&personId=%@&assignmentId=%@&role=MANAGER&managerId=%@&legalEntityId=%@",
                           ENDPOINT_HOLIDAYS_DETAILS, absenceId, personId, assignmentId, managerId, legalEntityId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:onSuccess errorBlock:onError];
}

#pragma mark - Rol activo (gerente / suplencia)

static NSString *const kHolidayRoleManager    = @"MANAGER";
static NSString *const kHolidayRoleSubstitute = @"SUBSTITUTE";

+ (BOOL)holidayResponse:(NSDictionary *)response hasRole:(NSString *)role {
    id roles = [response isKindOfClass:[NSDictionary class]] ? response[@"roles"] : nil;
    return [roles isKindOfClass:[NSArray class]] && [roles containsObject:role];
}

// Bandera global "Dias adicionales" (funcionalidades.diasAdicionales): solo en memoria, fail-closed.
static BOOL holidayAdditionalDaysEnabled = NO;

+ (void)setAdditionalDaysEnabled:(BOOL)enabled {
    holidayAdditionalDaysEnabled = enabled;
}

+ (BOOL)isAdditionalDaysEnabled {
    return holidayAdditionalDaysEnabled;
}

+ (BOOL)holidayResponseAdditionalDaysEnabled:(NSDictionary *)response {
    id features = [response isKindOfClass:[NSDictionary class]] ? response[@"funcionalidades"] : nil;
    id enabled = [features isKindOfClass:[NSDictionary class]] ? features[@"diasAdicionales"] : nil;
    return [enabled isKindOfClass:[NSNumber class]] && [enabled boolValue];
}

// HTTP 409 de balance/add = funcionalidad "Dias adicionales" apagada (codigo 4016).
+ (BOOL)isAdditionalDaysDisabledError:(id)error {
    if (![error isKindOfClass:[NSError class]]) return NO;
    for (id value in [[(NSError *)error userInfo] allValues]) {
        if ([value isKindOfClass:[NSHTTPURLResponse class]] && [(NSHTTPURLResponse *)value statusCode] == 409) {
            return YES;
        }
    }
    return NO;
}

+ (void)saveHolidayRoleWithManager:(BOOL)isManager substitute:(BOOL)isSubstitute personIdGerente:(NSString *)personIdGerente assignmentIdGerente:(NSString *)assignmentIdGerente {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    BOOL hasSubstitution = isSubstitute && personIdGerente.length > 0;
    [defaults setInteger:isManager forKey:@"HOLIDAYS_IS_MANAGER"];
    [defaults setInteger:hasSubstitution forKey:@"HOLIDAYS_IS_SUBSTITUTE"];
    [defaults setObject:hasSubstitution ? personIdGerente : @""            forKey:@"HOLIDAYS_SUBSTITUTE_MANAGER_PERSON_ID"];
    [defaults setObject:hasSubstitution ? (assignmentIdGerente ?: @"") : @"" forKey:@"HOLIDAYS_SUBSTITUTE_MANAGER_ASSIGNMENT_ID"];
    if (isManager) {
        [self activateHolidayManagerRole];
    } else if (hasSubstitution) {
        [self activateHolidaySubstituteRole];
    } else {
        [defaults setObject:@"" forKey:@"HOLIDAYS_MANAGER_PERSON_ID"];
        [defaults setObject:@"" forKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"];
        [defaults setObject:@"" forKey:@"HOLIDAYS_ROLE"];
    }
    [defaults synchronize];
}

+ (BOOL)holidayIsManagerFlag {
    return [[NSUserDefaults standardUserDefaults] integerForKey:@"HOLIDAYS_IS_MANAGER"] == 1;
}

+ (BOOL)holidayIsSubstituteFlag {
    return [[NSUserDefaults standardUserDefaults] integerForKey:@"HOLIDAYS_IS_SUBSTITUTE"] == 1;
}

+ (BOOL)holidayHasDualRole {
    return [self holidayIsManagerFlag] && [self holidayIsSubstituteFlag];
}

+ (BOOL)holidayIsSubstituteOnly {
    return [self holidayIsSubstituteFlag] && ![self holidayIsManagerFlag];
}

+ (BOOL)holidaySubstituteRoleActive {
    NSString *role = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ROLE"] ?: @"";
    return [role caseInsensitiveCompare:kHolidayRoleSubstitute] == NSOrderedSame;
}

+ (void)activateHolidayManagerRole {
    if (![self holidayIsManagerFlag]) {
        if ([self holidayIsSubstituteFlag]) [self activateHolidaySubstituteRole];
        return;
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:@"" forKey:@"HOLIDAYS_MANAGER_PERSON_ID"];
    [defaults setObject:@"" forKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"];
    [defaults setObject:kHolidayRoleManager forKey:@"HOLIDAYS_ROLE"];
    [defaults synchronize];
}

+ (void)activateHolidaySubstituteRole {
    if (![self holidayIsSubstituteFlag]) return;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:[defaults stringForKey:@"HOLIDAYS_SUBSTITUTE_MANAGER_PERSON_ID"] ?: @""     forKey:@"HOLIDAYS_MANAGER_PERSON_ID"];
    [defaults setObject:[defaults stringForKey:@"HOLIDAYS_SUBSTITUTE_MANAGER_ASSIGNMENT_ID"] ?: @"" forKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"];
    [defaults setObject:kHolidayRoleSubstitute forKey:@"HOLIDAYS_ROLE"];
    [defaults synchronize];
}

#pragma mark - Estatus de autorizar/rechazar (jobId)

NSString *const HolidaysVacationJobsDidFinishNotification = @"HolidaysVacationJobsDidFinishNotification";

static const NSTimeInterval kVacationActionPollInterval = 3.0;
// Espera visible (loader): después de 15 s se libera la pantalla con el aviso "en proceso".
static const NSTimeInterval kVacationActionPollTimeout = 15.0;
// Se sigue revisando en segundo plano hasta 3 min para refrescar la pantalla cuando Oracle termine.
static const NSTimeInterval kVacationActionBackgroundTimeout = 180.0;

+ (NSString *)vacationActionJobIdFromResponse:(id)data {
    if (![data isKindOfClass:[NSDictionary class]]) return nil;
    id dataNode = data[@"data"];
    if (![dataNode isKindOfClass:[NSDictionary class]]) return nil;
    id actionResponse = [dataNode[@"response"] isKindOfClass:[NSDictionary class]] ? dataNode[@"response"] : dataNode;
    id jobId = actionResponse[@"jobId"];
    if (!jobId || jobId == [NSNull null]) return nil;
    NSString *value = [[NSString stringWithFormat:@"%@", jobId] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    return value.length > 0 ? value : nil;
}

+ (void)collectAutoApprovalJobFromResponse:(id)data jobIds:(NSMutableArray<NSString *> *)jobIds notStarted:(BOOL *)notStarted {
    if (![data isKindOfClass:[NSDictionary class]]) return;
    id dataNode = data[@"data"];
    if (![dataNode isKindOfClass:[NSDictionary class]]) return;
    id response = dataNode[@"response"];
    if ([response isKindOfClass:[NSArray class]]) response = [(NSArray *)response firstObject];
    if (![response isKindOfClass:[NSDictionary class]]) return;
    id jobId = response[@"approvalJobId"];
    id status = response[@"approvalStatus"];
    NSString *jobIdValue = (jobId && jobId != [NSNull null]) ? [[NSString stringWithFormat:@"%@", jobId] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] : @"";
    if (jobIdValue.length > 0) {
        [jobIds addObject:jobIdValue];
    } else if ([status isKindOfClass:[NSString class]] && [(NSString *)status caseInsensitiveCompare:@"FAILED_TO_START"] == NSOrderedSame) {
        if (notStarted) *notStarted = YES;
    }
}

+ (void)waitForAutoApprovalJobs:(NSArray<NSString *> *)jobIds notStarted:(BOOL)notStarted defaultMessage:(NSString *)defaultMessage completion:(void (^)(NSString *message))completion {
    NSString *manualApproval = @"Las vacaciones se registraron, pero no se pudieron autorizar automáticamente. Deberán autorizarse desde Solicitudes de vacaciones.";
    if (jobIds.count == 0) {
        if (completion) completion(notStarted ? manualApproval : defaultMessage);
        return;
    }
    [self waitForVacationActionJobs:jobIds completion:^(NSString *failedMessage, BOOL timedOut) {
        NSString *message;
        if (notStarted || failedMessage) {
            message = manualApproval;
        } else if (timedOut) {
            message = @"Tu solicitud fue enviada y se encuentra en proceso. El cambio se reflejará en unos momentos.";
        } else {
            message = @"Vacaciones registradas y autorizadas correctamente.";
        }
        if (completion) completion(message);
    }];
}

+ (void)waitForVacationActionJobs:(NSArray<NSString *> *)jobIds completion:(void (^)(NSString *failedMessage, BOOL timedOut))completion {
    NSDate *startedAt = [NSDate date];
    [self pollVacationActionJobs:jobIds index:0 startedAt:startedAt timeout:kVacationActionPollTimeout failedMessage:nil completion:^(NSString *failedMessage, BOOL timedOut) {
        if (completion) completion(failedMessage, timedOut);
        if (timedOut && !failedMessage) {
            [self continueVacationJobsInBackground:jobIds startedAt:startedAt];
        }
    }];
}

// La espera visible se agotó pero Oracle sigue procesando: se continúa revisando sin loader y, al terminar
// (o agotarse el tiempo), se avisa a las pantallas abiertas para que se recarguen solas.
+ (void)continueVacationJobsInBackground:(NSArray<NSString *> *)jobIds startedAt:(NSDate *)startedAt {
    [self pollVacationActionJobs:jobIds index:0 startedAt:startedAt timeout:kVacationActionBackgroundTimeout failedMessage:nil completion:^(NSString *failedMessage, BOOL timedOut) {
        [[NSNotificationCenter defaultCenter] postNotificationName:HolidaysVacationJobsDidFinishNotification object:nil];
    }];
}

+ (void)pollVacationActionJobs:(NSArray<NSString *> *)jobIds index:(NSUInteger)index startedAt:(NSDate *)startedAt timeout:(NSTimeInterval)timeout failedMessage:(NSString *)failedMessage completion:(void (^)(NSString *failedMessage, BOOL timedOut))completion {
    if (index >= jobIds.count || -[startedAt timeIntervalSinceNow] > timeout) {
        BOOL timedOut = index < jobIds.count;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(failedMessage, timedOut);
        });
        return;
    }

    void (^retryLater)(void) = ^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(kVacationActionPollInterval * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self pollVacationActionJobs:jobIds index:index startedAt:startedAt timeout:timeout failedMessage:failedMessage completion:completion];
        });
    };

    NSString *urlString = [NSString stringWithFormat:@"%@/status/%@", ENDPOINT_HOLIDAYS_ACTION, jobIds[index]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlString]];
    [request setHTTPMethod:@"GET"];
    [request addValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [WorkerHolidayWS executeHolidaysRequest:request successBlock:^(id data) {
        NSDictionary *dataNode = [data isKindOfClass:[NSDictionary class]] && [data[@"data"] isKindOfClass:[NSDictionary class]] ? data[@"data"] : nil;
        NSString *status = dataNode[@"status"] && dataNode[@"status"] != [NSNull null] ? [NSString stringWithFormat:@"%@", dataNode[@"status"]] : @"PROCESSING";
        if ([status caseInsensitiveCompare:@"PROCESSING"] == NSOrderedSame) {
            retryLater();
            return;
        }
        NSString *nextFailed = failedMessage;
        if (!nextFailed && [status caseInsensitiveCompare:@"FAILED"] == NSOrderedSame) {
            id message = dataNode[@"message"];
            nextFailed = ([message isKindOfClass:[NSString class]] && [message length] > 0) ? message : @"Servicio no disponible en este momento, intente más tarde";
        }
        [self pollVacationActionJobs:jobIds index:index + 1 startedAt:startedAt timeout:timeout failedMessage:nextFailed completion:completion];
    } errorBlock:^(id error) {
        NSHTTPURLResponse *httpResponse = [error isKindOfClass:[NSError class]] ? [(NSError *)error userInfo][AFNetworkingOperationFailingURLResponseErrorKey] : nil;
        if ([httpResponse isKindOfClass:[NSHTTPURLResponse class]] && httpResponse.statusCode == 404) {
            // Job expirado o no registrado: no hay nada que esperar.
            [self pollVacationActionJobs:jobIds index:index + 1 startedAt:startedAt timeout:timeout failedMessage:failedMessage completion:completion];
            return;
        }
        // Error de red puntual: se reintenta hasta agotar el tiempo máximo.
        retryLater();
    }];
}

@end

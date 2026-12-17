//
//  WorkerHolidayWS.h
//  KokoTemplate
//
//  Created by Sergio on 7/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@class WorkerHolidayDatesVO;

NS_ASSUME_NONNULL_BEGIN

@interface WorkerHolidayWS : NSObject

+ (void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableArray*)dates successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)holidayBonus:(NSString *)employeNumber option:(NSString *)optionNumber selectedDate:(NSString *)selectedDate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getHolidaysSummaryWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)createVacationWithDates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Versión para gerente: solicita vacaciones a nombre de un colaborador (usa IDs del colaborador, no del logueado)
+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId comments:(NSString *)comments successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Igual al anterior, pero permite adjuntar managerId y employeeName (opcionales) para las notificaciones.
+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(NSString *)absenceTypeId comments:(nullable NSString *)comments managerId:(nullable NSString *)managerId employeeName:(nullable NSString *)employeeName successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Versión para el flujo gerente: enviar managerName + createdBy=="MANAGER" hace que el backend
// autorice automáticamente la solicitud. Para empleado se llaman los overloads anteriores.
+ (void)createVacationForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId dates:(NSArray *)dates absenceTypeId:(nullable NSString *)absenceTypeId comments:(nullable NSString *)comments managerId:(nullable NSString *)managerId employeeName:(nullable NSString *)employeeName managerName:(nullable NSString *)managerName createdBy:(nullable NSString *)createdBy successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Editar un periodo de vacaciones existente — PATCH /vacations (OAS v2). comments y personId obligatorios.
+ (void)editVacationWithAbsenceId:(long long)absenceId personId:(NSString *)personId dates:(NSArray *)dates comments:(NSString *)comments successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Versión gerente: enviar managerId + managerName + createdBy=="MANAGER" autoriza el reagendado en Oracle.
+ (void)editVacationWithAbsenceId:(long long)absenceId personId:(NSString *)personId dates:(NSArray *)dates comments:(NSString *)comments managerId:(nullable NSString *)managerId managerName:(nullable NSString *)managerName createdBy:(nullable NSString *)createdBy successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getVacationTypesWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Ejecuta una petición del módulo de vacaciones. Si la sesión venció (HTTP 401 de los servicios nuevos o
// errorCode -6 de los legacy) muestra "La sesión ha expirado" y manda al login, igual que el resto de la app;
// en ese caso no se llama a successBlock/errorBlock para que la pantalla no muestre otra alerta.
+ (void)executeHolidaysRequest:(NSMutableURLRequest *)request successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Tipos de vacaciones de un colaborador específico (flujo gerente agendando a nombre del colaborador).
+ (void)getVacationTypesForPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getHolidayDetailsWithAbsenceId:(long long)absenceId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)cancelVacationsWithAbsenceIds:(NSArray<NSNumber *> *)absenceIds personId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

#pragma mark - Tipos de vacaciones y fecha límite

// Tipos de /vacations/types como NSDictionary {id, name, diasDisponibles, fechaLimite?}. fechaLimite (yyyy-MM-dd)
// es el último día en que se pueden usar los días de ese tipo; puede no venir.
+ (NSArray<NSDictionary *> *)vacationTypesFromResponse:(id)data;

// "{días} días disponibles · hasta el dd/MM/yyyy" (sin fecha: "{días} días disponibles").
+ (NSString *)vacationTypeDaysText:(NSDictionary *)type;

// Fecha límite del tipo indicado; si no viene typeId, la más lejana de los tipos con días > 0
// (si ninguno tiene días, la más lejana de todos). nil si la API no envía fechas.
+ (nullable NSString *)vacationLimitForTypeId:(nullable NSString *)typeId inTypes:(NSArray<NSDictionary *> *)types;

// La fecha límite más lejana de todos los tipos (reagendar: no se sabe de qué tipo es la ausencia).
+ (nullable NSString *)latestVacationLimitInTypes:(NSArray<NSDictionary *> *)types;

// yyyy-MM-dd -> NSDate (inicio del día); nil si no es válida.
+ (nullable NSDate *)dateFromIsoDay:(nullable NSString *)isoDay;

// yyyy-MM-dd del día de la fecha (sin hora).
+ (NSString *)isoDayFromDate:(NSDate *)date;

// Mensaje cuando hay fechas después de la fecha límite del tipo (o "vencieron" si la fecha límite ya pasó).
+ (NSString *)vacationLimitMessageForType:(NSDictionary *)type;

#pragma mark - Fechas reales de un periodo (calendarios de vacaciones)

// Lee del diccionario de un periodo sus fechas reales y medios días y los guarda en el VO:
//  - resumen: "absenceDates" / "halfDayDates" (arrays yyyy-MM-dd)
//  - detalle: "days" [{AbsenceDate, Duration}] (Duration < 1 = medio día); tiene prioridad sobre el resumen.
// Lo que no venga se deja como estaba (nil = se pinta el rango fec_ini–fec_fin, como antes).
+ (void)applyRealDatesFromPeriod:(nullable id)period toDatesVO:(nullable WorkerHolidayDatesVO *)datesVO;

// Fecha (inicio del día) en cualquiera de los formatos que mandan los servicios: "Lunes, 25-07-2026",
// "Lunes 25-07-2026", "25-07-2026", "2026-07-25" o "2026-07-25T00:00:00". nil si no es válida.
+ (nullable NSDate *)dateFromPeriodString:(nullable NSString *)raw;

// Días del periodo que se pintan, con el formato indicado (ej. "dd-MM-yyyy") y en orden. Solo las fechas
// reales (absenceDates) dentro del rango; sin ese dato, todo el rango fec_ini–fec_fin. Se recorre por día
// (sin hora) para que el último día siempre se incluya.
+ (NSArray<NSString *> *)realDaysOfPeriod:(nullable WorkerHolidayDatesVO *)datesVO format:(NSString *)format;

// Medios días del periodo con el formato indicado (se pintan solo con borde). Usa halfDayDates; si no
// vienen, solo se sabe con certeza cuando el periodo es de un día y dura menos de 1 (igual que Android).
+ (NSArray<NSString *> *)halfDaysOfPeriod:(nullable WorkerHolidayDatesVO *)datesVO format:(NSString *)format;

@end

NS_ASSUME_NONNULL_END

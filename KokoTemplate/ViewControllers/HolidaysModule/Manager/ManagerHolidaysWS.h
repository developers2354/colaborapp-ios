//
//  ManagerHolidaysWS.h
//  KokoTemplate
//
//  Created by Sergio on 7/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Se publica cuando los jobs que siguieron en segundo plano terminan: las pantallas abiertas se recargan.
extern NSString *const HolidaysVacationJobsDidFinishNotification;

@interface ManagerHolidaysWS : NSObject

+ (void)managerHolidayRejectAndAutorization:(NSString *)employeNumber option:(NSString *)optionNumber center:(NSString *)centersNumber managerNumber:(NSString *)managerNumber replacementNumber:(NSString *)replacementNumber status:(NSString *)status workerName:(NSString *)workerName iduAutorization:(NSString *)iduAutorization comments:(NSString *)comments dates:(NSMutableArray*)dates successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)managerCalendar:(NSString *)employeNumber option:(NSString *)optionNumber query:(NSString *)queryNumber managerNumber:(NSString *)managerNumber center:(NSString *)centersNumber replacementNumber:(NSString *)replacementNumber startDate:(NSString *)startDate endDate:(NSString *)endDate workerName:(NSString *)workerName monthNumber:(NSString *)monthNumber yearNumber:(NSString *)yearNumber typeRequest:(NSString *)typeRequest successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)managerAdditionalDays:(NSString *)employeNumber option:(NSString *)optionNumber managerNumber:(NSString *)managerNumber additionalDays:(NSString *)additionalDays comment:(NSString *)comment otherComment:(NSString *)otherComment successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)addHolidayBalance:(NSString *)personNumber assignmentNumber:(NSString *)assignmentNumber value:(NSString *)value personId:(nullable NSString *)personId numGerente:(nullable NSString *)numGerente iduMotivo:(NSInteger)iduMotivo desMotivo:(nullable NSString *)desMotivo desOtroMotivo:(nullable NSString *)desOtroMotivo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getDepartmentsWithPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getTeamDataWithManagerId:(NSString *)managerId departmentId:(NSString *)departmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getCalendarTeamDataWithMonth:(NSInteger)month year:(NSInteger)year managerId:(NSString *)managerId departmentId:(nullable NSString *)departmentId query:(nullable NSString *)query successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)getTeamDataWithManagerId:(nullable NSString *)managerId assignmentId:(nullable NSString *)assignmentId departmentId:(nullable NSString *)departmentId month:(NSInteger)month year:(NSInteger)year query:(nullable NSString *)query limit:(NSInteger)limit successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)searchWorkersWithPersonId:(NSString *)personId assignmentId:(NSString *)assignmentId displayName:(NSString *)displayName successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getCollaboratorSummaryWithAssignmentId:(NSString *)assignmentId personId:(NSString *)personId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId role:(NSString *)role successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getCollaboratorSummaryWithAssignmentId:(NSString *)assignmentId personId:(NSString *)personId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId role:(NSString *)role month:(NSInteger)month year:(NSInteger)year successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)saveSubstitution:(NSString *)numEmpleado personId:(NSString *)personId nombrePersona:(NSString *)nombrePersona fechaAlta:(NSString *)fechaAlta fechaFin:(NSString *)fechaFin assignmentIdGerente:(NSString *)assignmentIdGerente personIdGerente:(NSString *)personIdGerente puesto:(NSString *)puesto successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getHolidayRoleForEmployee:(NSString *)numEmpleado successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)searchSubstitutionWorkersWithDepartmentId:(NSString *)departmentId displayName:(NSString *)displayName personId:(NSString *)personId assignmentId:(NSString *)assignmentId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)getCurrentSubstitutionForManagerPersonId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)deleteSubstitutionWithId:(NSInteger)substitutionId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)updateSubstitutionExpirationWithId:(NSInteger)substitutionId endDate:(NSString *)endDate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)getEmployeePhotoWithPersonId:(NSString *)personId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// Catálogo de motivos para captura de días adicionales (reemplaza al endpoint legado
// `managerAdditionalDays` con opcion=15). Response: data.response = [{id, nombre}, ...].
+ (void)getVacationReasonsWithSuccessBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)vacationActionWithFolioId:(NSString *)folioId managerId:(NSString *)managerId action:(NSString *)action successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)vacationActionWithFolioId:(NSString *)folioId managerId:(NSString *)managerId employeePersonId:(nullable NSString *)employeePersonId action:(NSString *)action comments:(nullable NSString *)comments autorizo:(nullable NSString *)autorizo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

// PATCH /vacations/action responde de inmediato con un jobId y Oracle aplica el cambio en segundo plano.
+ (nullable NSString *)vacationActionJobIdFromResponse:(id)data;

// Lee approvalJobId / approvalStatus de la respuesta de POST /vacations (solo vienen con createdBy = MANAGER).
+ (void)collectAutoApprovalJobFromResponse:(id)data jobIds:(NSMutableArray<NSString *> *)jobIds notStarted:(BOOL *)notStarted;

// Espera la autorización automática de lo que agendó el gerente/suplente y devuelve el mensaje a mostrar
// (la vacación siempre quedó registrada). Sin jobs ni FAILED_TO_START devuelve defaultMessage.
+ (void)waitForAutoApprovalJobs:(NSArray<NSString *> *)jobIds notStarted:(BOOL)notStarted defaultMessage:(NSString *)defaultMessage completion:(void (^)(NSString *message))completion;

// Consulta GET /vacations/action/status/{jobId} de cada job hasta que deja de estar en PROCESSING (loader máximo 15 s).
// completion: failedMessage != nil si Oracle rechazó alguna acción; timedOut = YES si se agotó la espera visible;
// en ese caso se sigue revisando en segundo plano (hasta 3 min) y al final se publica HolidaysVacationJobsDidFinishNotification.
// Se llama en main thread.
+ (void)waitForVacationActionJobs:(NSArray<NSString *> *)jobIds completion:(void (^)(NSString * _Nullable failedMessage, BOOL timedOut))completion;

+ (void)getCollaboratorPeriodsWithEmployeeNumber:(NSString *)employeeNumber managerNumber:(NSString *)managerNumber personId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

#pragma mark - Rol activo (gerente / suplencia)

// Un gerente puede ser además suplente de otro gerente. GET /employee/{num} devuelve ambos contextos:
//  - GERENTE   : personId / assignmentId propios (HOLIDAYS_PERSON_ID / HOLIDAYS_ASSIGNMENT_ID)
//  - SUPLENCIA : personIdGerente / assignmentIdGerente del gerente suplido
// Las pantallas leen HOLIDAYS_ROLE y HOLIDAYS_MANAGER_* (vacío = IDs propios), así que activar un rol
// solo cambia esas llaves. Por defecto se entra como MANAGER si es gerente (igual que Android).
+ (void)saveHolidayRoleWithManager:(BOOL)isManager substitute:(BOOL)isSubstitute personIdGerente:(NSString *)personIdGerente assignmentIdGerente:(NSString *)assignmentIdGerente;
// true si roles[] de GET /employee/{num} incluye `role` (LIDER, SUPLENTE, ...). Los roles los calcula la API.
+ (BOOL)holidayResponse:(NSDictionary *)response hasRole:(NSString *)role;
// true solo si GET /employee/{num} trae funcionalidades.diasAdicionales == true (fail-closed).
+ (BOOL)holidayResponseAdditionalDaysEnabled:(NSDictionary *)response;
// Bandera global "Dias adicionales": solo en memoria (no se persiste); arranca apagada.
+ (void)setAdditionalDaysEnabled:(BOOL)enabled;
+ (BOOL)isAdditionalDaysEnabled;
+ (BOOL)holidayHasDualRole;
+ (BOOL)holidayIsSubstituteOnly;
+ (BOOL)holidaySubstituteRoleActive;
// Opción "Gerente": su propio equipo (si solo es suplente conserva el contexto de suplencia).
+ (void)activateHolidayManagerRole;
// Opción "Suplencia": equipo del gerente suplido.
+ (void)activateHolidaySubstituteRole;

+ (void)getHolidayDetailsForManagerWithAbsenceId:(long long)absenceId personId:(NSString *)personId assignmentId:(NSString *)assignmentId legalEntityId:(NSString *)legalEntityId managerId:(NSString *)managerId successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

NS_ASSUME_NONNULL_END

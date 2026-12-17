//
//  LoansSavingFoundFacade.h
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LoansSavingFoundFacade : NSObject

+(void)savingFundWithEmployeeNumber:(NSString*)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+(void)withdrawConsult:(NSString *)number service:(NSString *)keyService margenCredito:(NSString *)margencredito ahorroAdicional:(NSString *)ahorro successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)checkPaymentsMethod:(NSString *)number service:(NSString *)keyService option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)sendPayment:(NSString *)number service:(NSString *)keyService fondoTrabajador:(NSString *)fondo ahorroAdicional:(NSString *)ahorro cuentaCorriente:(NSString *)cuenta claveRetiro:(NSString *)clave traspaso:(NSString *)traspaso successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)savingsConsultAndSave:(NSString *)number option:(NSString *)option ahorroAdicional:(NSString *)ahorro successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)myMovementsService:(NSString *)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)withdrawOtpConsult:(NSString *)number service:(NSString *)keyService successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
@end

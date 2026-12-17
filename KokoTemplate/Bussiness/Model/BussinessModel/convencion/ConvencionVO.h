//
//  ConvencionVO.h
//  KokoTemplate
//
//  Created by Francisca Romero Valverde on 03/10/25.
//  Copyright © 2025 Coppel. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ConvencionVO : BaseWSResponseVO
@property (nonatomic, assign) NSInteger convencion_id;
@property (nonatomic, copy) NSString *nom_convencion;
@property (nonatomic, copy) NSString *url_banner;
@property (nonatomic, copy) NSString *numero_colaborador;
@property (nonatomic, copy) NSString *nombre_completo;
@property (nonatomic, copy) NSString *nombre_acompanante_completo;
@property (nonatomic, copy) NSString *hotel_asignado;
@property (nonatomic, copy) NSString *vuelo_ida;
@property (nonatomic, copy) NSString *vuelo_regreso;
@property (nonatomic, copy) NSString *hora_reservacion_salida;
@property (nonatomic, copy) NSString *hora_reservacion_entrada;
@end

NS_ASSUME_NONNULL_END

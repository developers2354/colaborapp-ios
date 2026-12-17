//
//  NoticesVO.h
//  KokoTemplate
//
//  Created by Uriel on 19/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface NoticesVO : BaseWSResponseVO
@property (nonatomic, assign) int idu_avisos;
@property (nonatomic, strong) NSString *des_titulo;
@property (nonatomic, strong) NSString *fec_comunicado;
@property (nonatomic, assign) int opc_visto;
@property (nonatomic, assign) int clv_edito;
@end

NS_ASSUME_NONNULL_END

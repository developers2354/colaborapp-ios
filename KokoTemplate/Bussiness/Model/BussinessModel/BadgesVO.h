//
//  BadgesVO.h
//  KokoTemplate
//
//  Created by Uriel Tovar on 25/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BadgesVO : BaseWSResponseVO
@property (nonatomic, assign) long num_noVistosComunicados;
@property (nonatomic, assign) long num_noVistosVideos;
@property (nonatomic, assign) long num_noVistosCampana;
@property (nonatomic, assign) long opc_encuesta;
@end

NS_ASSUME_NONNULL_END

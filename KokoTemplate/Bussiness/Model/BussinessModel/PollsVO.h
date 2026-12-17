//
//  PollsVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/19/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface PollsVO : BaseWSResponseVO

@property (nonatomic, assign) int idu_encuesta;
@property (nonatomic, strong) NSString *des_encabezado;
@property (nonatomic, strong) NSString *img_encuestaPreview;
@property (nonatomic, strong) NSString *img_encuestaLanding;
@property (nonatomic, assign) int clv_estatus;

@end

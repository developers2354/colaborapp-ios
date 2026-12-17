//
//  DetailNoticesVO.h
//  KokoTemplate
//
//  Created by Uriel on 19/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface DetailNoticesVO : BaseWSResponseVO
@property (nonatomic, assign) int idu_avisos;
@property (nonatomic, strong) NSString *img_coppel;
@property (nonatomic, strong) NSString *des_encabezado;
@property (nonatomic, strong) NSString *des_titulo;
@property (nonatomic, strong) NSString *des_contenido;
@property (nonatomic, strong) NSString *img_avisoPreview;
@property (nonatomic, strong) NSString *url_pdf;
@end

NS_ASSUME_NONNULL_END

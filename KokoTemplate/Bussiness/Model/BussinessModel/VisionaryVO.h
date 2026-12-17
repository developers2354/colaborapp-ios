//
//  VisionaryVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/19/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface VisionaryVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *idu_videos;
@property (nonatomic, strong) NSString *des_titulo;
@property (nonatomic, strong) NSString *fec_video;
@property (nonatomic, strong) NSString *img_videoPreview;
@property (nonatomic, assign) int num_vistas;
@property (nonatomic, assign) int opc_visto;
@property (nonatomic, assign) int clv_edito;

@end

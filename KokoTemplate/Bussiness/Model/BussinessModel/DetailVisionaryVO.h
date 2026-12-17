//
//  DetailVisionaryVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/19/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "LikeDesLikeVO.h"

@interface DetailVisionaryVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *idu_videos;
@property (nonatomic, strong) NSString *des_titulo;
@property (nonatomic, strong) NSString *fec_video;
@property (nonatomic, strong) NSString *des_contenido;
@property (nonatomic, strong) NSString *des_dislike;
@property (nonatomic, strong) NSString *des_like;
@property (nonatomic, strong) NSString *url_videoPreview;
@property (nonatomic, assign) int num_vistas;
@property (nonatomic, assign) int opc_visto;
@property (nonatomic, assign) int clv_tipolog;
@property (nonatomic) NSMutableArray<LikeDesLikeVO*>*opc_dislike;
@property (nonatomic) NSMutableArray<LikeDesLikeVO*>*opc_like;

@end

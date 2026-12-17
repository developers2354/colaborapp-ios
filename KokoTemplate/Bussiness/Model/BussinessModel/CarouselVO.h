//
//  CarouselVO.h
//  KokoTemplate
//
//  Created by Uriel Tovar on 25/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface CarouselVO : BaseWSResponseVO
@property (nonatomic, assign) int clv_visionarios;
@property (nonatomic, assign) int idu_videos;
@property (nonatomic, strong) NSString *img_caratula;
@property (nonatomic, strong) NSString *src;
@property (nonatomic, strong) NSString *url_link;

@end

NS_ASSUME_NONNULL_END

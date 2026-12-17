//
//  ContentVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 21/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ContentVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *body;
@property (nonatomic, strong) NSString *created_at;
@property (nonatomic, strong) NSString *updated_at;
@property (nonatomic, strong) NSString *image_url;
@property (nonatomic, strong) NSString *slug;
@property (nonatomic, strong) NSString *header;
@property (nonatomic, strong) NSString *footer;
@property (nonatomic, strong) NSData *imageData;

@end

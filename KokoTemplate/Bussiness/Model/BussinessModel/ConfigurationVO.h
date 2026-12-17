//
//  ConfigurationVO.h
//  KokoTemplate
//
//  Created by Erick on 12/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ConfigurationVO : BaseWSResponseVO

@property (nonatomic, assign) BOOL welcome_enabled;
@property (nonatomic, assign) BOOL tutorial_enabled;
@property (nonatomic, assign) BOOL maintenance_enabled;
@property (nonatomic, assign) BOOL account_activation;
@property (nonatomic, assign) BOOL fb_enabled;
@property (nonatomic, assign) BOOL tw_enabled;
@property (nonatomic, assign) BOOL g_enabled;
@property (nonatomic, assign) BOOL profile_enabled;
@property (nonatomic, assign) BOOL contact_enabled;
@property (nonatomic, assign) BOOL faq_enabled;
@property (nonatomic, assign) BOOL content_enabled;
@property (nonatomic, assign) BOOL dashboard_banner;
@property (nonatomic, assign) BOOL dashboard_message;
@property (nonatomic, assign) BOOL dashboard_content;
@property (nonatomic, assign) BOOL noticeOfPrivacy;
@property (nonatomic, assign) BOOL contact_message;

@end

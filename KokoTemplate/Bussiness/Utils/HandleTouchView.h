//
//  HandleTouchView.h
//  KokoTemplate
//
//  Created by Uriel on 27/02/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HandleTouchView : NSObject
@property Baseblock hideKeyboardAction;
-(void)setKeyboardActionBlock:(Baseblock)block;
-(void)handleSingleTap:(UITapGestureRecognizer *) sender;
@end

NS_ASSUME_NONNULL_END

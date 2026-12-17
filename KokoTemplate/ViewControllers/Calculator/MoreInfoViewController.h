//
//  MoreInfoViewController.h
//  KokoTemplate
//
//  Created by Sergio on 30/10/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol MoreInfoModalDelegate <NSObject>
@optional
-(void)closeModal;
@end

@interface MoreInfoViewController : UIViewController
@property(nonatomic,weak)id <MoreInfoModalDelegate>delegate;
@end

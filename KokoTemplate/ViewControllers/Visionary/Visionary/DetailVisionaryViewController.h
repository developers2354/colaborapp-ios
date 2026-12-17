//
//  DetailVisionaryViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "VisionaryVO.h"
#import "OptLikeDisLikeViewController.h"

@interface DetailVisionaryViewController : UIViewController <OptLikeDisLikeViewControllerDelegate, DeskChatViewControllerDelegate>
@property (strong, nonatomic) VisionaryVO *visionaryVO;
@property (strong, nonatomic) NSString *accessOption;
@property (strong, nonatomic) NSString *replayOption;

@end

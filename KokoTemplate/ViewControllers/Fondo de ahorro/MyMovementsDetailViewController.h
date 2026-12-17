//
//  MyMovementsDetailViewController.h
//  KokoTemplate
//
//  Created by Sergio on 21/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MyMovementsVO.h"

@interface MyMovementsDetailViewController : UIViewController <DeskChatViewControllerDelegate>

@property (strong, nonatomic)  MyMovementsVO *movementsVO;

@end

//
//  ReasonForRejectionViewController.h
//  KokoTemplate
//
//  Created by Sergio on 4/5/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReasonForRejectionViewController : UIViewController <UITextViewDelegate, DeskChatViewControllerDelegate>
@property (strong, nonatomic) WorkerRequestVO *workerVO;
@property (nonatomic, strong) NSString *managerComments;

@end

NS_ASSUME_NONNULL_END

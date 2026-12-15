//
//  InviteUserIntoGroupViewController.h

//
//  Created by Lawrence Zhang on 2018/10/17.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
#import "GGTalkLoginUtility.h"

NS_ASSUME_NONNULL_BEGIN
@protocol NoneChatViewControllerDelegate;
@interface InviteUserIntoGroupViewController : GGTalkBaseViewController<NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayGroup> group;
@end

NS_ASSUME_NONNULL_END

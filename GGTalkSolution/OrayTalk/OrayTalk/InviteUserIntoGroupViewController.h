//
//  InviteUserIntoGroupViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/10/17.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"

NS_ASSUME_NONNULL_BEGIN
@protocol NoneChatViewControllerDelegate;
@interface InviteUserIntoGroupViewController : OrayTalkBaseViewController<NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayTalkGroup> group;
@end

NS_ASSUME_NONNULL_END

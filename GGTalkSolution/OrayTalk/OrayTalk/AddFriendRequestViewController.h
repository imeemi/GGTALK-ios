//
//  AddFriendRequestViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/22.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN

@interface AddFriendRequestViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkUser> targetUser;

@end

NS_ASSUME_NONNULL_END

//
//  AddFriendRequestViewController.h

//
//  Created by Lawrence Zhang on 2019/9/22.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
#import "GGTalkLoginUtility.h"
#import "GGTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN

@interface AddFriendRequestViewController : GGTalkBaseViewController
@property(nonatomic, strong)id<IOrayUser> targetUser;

@end

NS_ASSUME_NONNULL_END

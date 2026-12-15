//
//  ApplyFriendViewController.h
//  OrayTalk
//
//  Created by ty on 2019/11/9.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface ApplyFriendViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkUser> selectedUser;
@end

NS_ASSUME_NONNULL_END

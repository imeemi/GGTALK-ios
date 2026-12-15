//
//  ApplyFriendViewController.h

//
//  Created by ty on 2019/11/9.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface ApplyFriendViewController : GGTalkBaseViewController
@property(nonatomic, strong)id<IOrayUser> selectedUser;
@end

NS_ASSUME_NONNULL_END

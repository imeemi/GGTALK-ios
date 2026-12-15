//
//  ModifyGroupInfoViewController.h

//
//  Created by Lawrence Zhang on 2018/10/15.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkLoginUtility.h"
#import "GGTalkBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface ModifyGroupInfoViewController : GGTalkBaseViewController
@property(strong, nonatomic)id<IOrayGroup> group;
@end

NS_ASSUME_NONNULL_END

//
//  ModifyGroupInfoViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/10/15.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkLoginUtility.h"
#import "OrayTalkBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface ModifyGroupInfoViewController : OrayTalkBaseViewController
@property(strong, nonatomic)id<IOrayTalkGroup> group;
@end

NS_ASSUME_NONNULL_END

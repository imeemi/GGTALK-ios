//
//  ChooseGroupTableViewController.h
//  OrayTalk
//
//  Created by ty on 2019/11/4.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN

@interface ChooseGroupTableViewController : UITableViewController
- (void)setUser:(id<IOrayTalkUser>)user;
@end

NS_ASSUME_NONNULL_END

//
//  RecentChatListViewController.h

//
//  Created by Ping Zhang on 12/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
@interface RecentChatListViewController : GGTalkBaseViewController
@property(nonatomic, strong)RecentListBox* recentListBox;
-(void)friendRTDataRefreshCompleted;
-(void)setTotalMessageBadge:(NSUInteger)count;
@end

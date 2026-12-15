//
//  RecentChatListViewController.h
//  OrayTalk
//
//  Created by Ping Zhang on 12/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
@interface RecentChatListViewController : OrayTalkBaseViewController
@property(nonatomic, strong)RecentListBox* recentListBox;
-(void)friendRTDataRefreshCompleted;
-(void)setTotalMessageBadge:(NSUInteger)count;
@end

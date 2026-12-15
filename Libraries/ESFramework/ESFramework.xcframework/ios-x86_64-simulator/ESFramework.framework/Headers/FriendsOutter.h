//
//  FriendsOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 13-12-17.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FriendsOutterDelegate.h"
#import "BaseOutter.h"
@interface FriendsOutter : BaseOutter
- (id)init __attribute__((unavailable("Not support")));
//用户处理FriendsOutter的事件委托
@property (nonatomic, weak)NSMutableArray<id<FriendsOutterDelegate>>* friendsOutterDelegates;
// Summary:
//     获取所有在线的好友列表。
- (NSArray *)getAllOnlineFriends;
- (NSArray *)getAllOnlineFriendsWithMsgIndex:(uint *)msgIndex;
//
// Summary:
//     获取好友列表。
- (NSArray *)getFriends:(NSString *)withTag;
- (NSArray *)getFriends:(NSString *)withTag withMsgIndex:(uint *)msgIndex;
@end

//
//  FriendsOutterDelegate.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 13-12-17.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol FriendsOutterDelegate <NSObject>
@optional
// Summary:
//     当好友上线时，触发此事件。参数为好友的UserID
- (void)friendConnected : (NSString *)friendID;
//
// Summary:
//     当好友下线时，触发此事件。参数为好友的UserID
- (void)friendOffline : (NSString *)friendID;
@end

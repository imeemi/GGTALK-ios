//
//  GroupOutterDelegate.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 14-1-3.
//  Copyright (c) 2014年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol GroupOutterDelegate <NSObject>
@optional
//
// Summary:
//     当组成员上线时，触发该事件。参数：MemberID
- (void)groupmateConnected:(NSString *)groupmateID;
//
// Summary:
//     当组成员下线时，触发该事件。参数：MemberID
- (void)groupmateOffline:(NSString *)groupmateID;
// Summary:
//     当接收到某个组内的广播消息（包括大数据块信息）时，触发此事件。参数：broadcasterID - groupID - broadcastType
//     - broadcastContent。 如果broadcasterID为null，表示是服务端发送的广播。
- (void)broadcastReceivedFromUser:(NSString *)broadcasterID
              withGroupID:(NSString *)groupID
            broadcastType:(NSInteger)broadcastType
         broadcastContent:(NSData *)content
                  withTag:(NSString *)tag;

@end

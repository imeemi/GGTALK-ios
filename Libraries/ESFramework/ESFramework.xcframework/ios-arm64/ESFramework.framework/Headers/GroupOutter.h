//
//  GroupOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 14-1-3.
//  Copyright (c) 2014年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GroupOutterDelegate.h"
#import "Groupmates.h"
#import "BaseOutter.h"
@interface GroupOutter : BaseOutter
- (id)init __attribute__((unavailable("Not support")));
//groupOutter委托成员
@property (nonatomic, weak)NSMutableArray<id<GroupOutterDelegate>>* groupOutterDelegates;
// Summary:
//     在组内广播信息。
//
// Parameters:
//   groupID:
//     接收广播信息的组ID
//
//   broadcastType:
//     广播信息的类型
//
//   broadcastContent:
//     信息的内容
//
//   action:
//     当通道繁忙时采取的操作。
- (void)broadcastToGroup:(NSString *)groupID
       withBroadcastType:(int)broadcastType
    withBroadcastContent:(NSData *)broadcastContent
         actionIndicator:(ActionTypeOnChannelIsBusy)action;
- (void)broadcastToGroup:(NSString *)groupID
       withBroadcastType:(int)broadcastType
    withBroadcastContent:(NSData *)broadcastContent
         actionIndicator:(ActionTypeOnChannelIsBusy)action withMsgIndex:(uint *)msgIndex;
// Summary:
//     在组内广播信息。
//
// Parameters:
//   groupID:
//     接收广播信息的组ID
//
//   broadcastType:
//     广播信息的类型
//
//   broadcastContent:
//     信息的内容
//
//   action:
//     当通道繁忙时采取的操作。
- (Groupmates *)getGroupMembersByGroupID:(NSString *)groupID;
- (Groupmates *)getGroupMembersByGroupID:(NSString *)groupID withMsgIndex:(uint *)msgIndex;

-(void)broadcastBlobToGroup:(NSString *)groupID
            withBroadcastType:(int)broadcastType
            withBlobContent:(NSData *)blobContent
                    withTag:(NSString *)tag
                   fragSize:(uint)fragmentSize;
-(void)broadcastBlobToGroup:(NSString *)groupID
          withBroadcastType:(int)broadcastType
            withBlobContent:(NSData *)blobContent
                    withTag:(NSString *)tag
                   fragSize:(uint)fragmentSize
               withMsgIndex:(uint *)msgIndex;
@end

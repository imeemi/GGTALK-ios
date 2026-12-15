//
//  RapidPassiveEngineDelegate.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-7.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LogonResponse.h"
#import "ESMessageType.h"
@protocol RapidPassiveEngineDelegate <NSObject>
@optional
- (void) networkUnavailability;
- (void) networkAvailability;
// Summary:
//     当客户端与服务器的TCP连接断开时，将触发此事件。
- (void) connectionInterrupted:(NSError *)error;
//
// Summary:
//     自动重连开始时，触发此事件。如果重连成功则将重新登录，并触发RelogonCompleted事件。
- (void) connectionRebuildStart;
//
// Summary:
//     当断线重连成功时，会自动登录服务器验证用户账号密码，并触发此事件。如果验证失败，则与服务器的连接将会断开，且后续不会再自动重连。事件参数表明了登录验证的结果。
- (void) relogonCompletedWithResponse : (LogonResponse *) logonResponse;

- (void)readDataWithTimeout;

- (void)writeDataWithTimeout:(ESMessageType)msg bytesDone:(NSUInteger)length withMessageBody:(id)body withMsgIndex:(NSInteger)msgIndex;

//当socket完成发送数据之后会触发此事件，消息体为消息具体的内容，有可能为空，如心跳消息等，他的body是nil
- (void)writeDataCompleted:(ESMessageType)msg withMessageBody:(id)body withMsgIndex:(NSInteger)msgIndex;

- (void)socketDisconnected;

- (void)messageReceivedFromUser:(NSString *)sourceUserID fromClientType:(ClientTypeEnum)cType informationType:(int)infoType content:(NSData *)msg tag:(NSString *)tag;
-(void)echoMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUser:(NSString*)sourceUserId informationType:(int)infoType content:(NSData*)msg tag:(NSString*)tag;
@end

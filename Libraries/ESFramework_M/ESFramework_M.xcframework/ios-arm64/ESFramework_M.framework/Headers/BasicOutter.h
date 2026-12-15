//
//  BasicOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 13-12-20.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LogonResponse.h"
#import "BasicOutterDelegate.h"
#import "BaseOutter.h"
@interface BasicOutter : BaseOutter
// Summary:
//     获取当前AS上的所有在线的用户列表。【该方法仅仅用于demo和测试】
- (NSArray<NSString*> *) getAllOnlineUsers;
- (NSArray<NSString*> *) getAllOnlineUsersWithMsgIndex : (uint *)msgIndex;
//
// Summary:
//     查询用户是否在线。
- (BOOL) isUserOnline : (NSString *)userID;
- (BOOL) isUserOnline:(NSString *)userID withMsgIndex : (uint *)msgIndex;
//
// Summary:
//     命令服务端将目标用户踢出。如果目标用户不在当前AS上，则直接返回。
//
// Parameters:
//   targetUserID:
//     要踢出的用户ID
- (void) kickOutWithUserID: (NSString *)targetUserID;
- (void) kickOutWithUserID:(NSString *)targetUserID withMsgIndex:(uint *)msgIndex;
//
// Summary:
//     客户端登陆验证。IRapidPassiveEngine会在初始化时，自动调用该方法来验证用户账号密码。
//
// Parameters:
//   systemToken:
//     系统标志。用于验证客户端是否与服务端属于同一系统。
//
//   password:
//     登陆密码
- (LogonResponse *) logonWithSystemToken : (NSString *)systemToken withPassword: (NSString *)password;

- (LogonResponse *) logonWithSystemToken : (NSString *)systemToken withPassword: (NSString *)password withMsgIndex:(uint *)msgIndex;
//
// Summary:
//     ping服务器。在应用层模拟ping，比普通的ICMP的ping大一些（如8-10ms）。
//
// Returns:
//     ping耗时，单位毫秒
- (NSTimeInterval)ping;
- (NSTimeInterval)pingWithMsgIndex : (uint *)msgIndex;
//
// Summary:
//     ping其他在线用户(通过服务器中转)。 如果目标用户不在线，将抛出Timeout异常。
//
// Parameters:
//   targetUserID:
//     要Ping的目标用户ID
//
// Returns:
//     ping耗时，单位毫秒
/*
- (NSTimeInterval)pingByServerWithUserID:(NSString *)targetUserID;
- (NSTimeInterval)pingByServerWithUserID:(NSString *)targetUserID withMsgIndex:(uint *)msgIndex;*/
//
// Summary:
//     向服务器发送心跳消息。被框架ESPlus.Application.Basic.Passive.HeartBeater使用。
- (void)sendHeartBeatMessage;
- (void)sendHeartBeatMessageWithMsgIndex : (uint *)msgIndex;
//
// Summary:
//     获取自己的IPE。
//
// Returns:
//     通常是经过NAT之后的IPE
- (IPEndPoint *)getMyIPE;
- (IPEndPoint *)getMyIPEWithMsgIndex:(uint *)msgIndex;
//
// Summary:
//     获取某个在线用户的IPE。如果用户不在线，则返回null。
//
// Returns:
//     通常是经过NAT之后的IPE
/*
- (IPEndPoint *)getIPEWithUserID:(NSString *)queryUserID;
- (IPEndPoint *)getIPEWithUserID:(NSString *)queryUserID withMsgIndex:(uint *)msgIndex;
*/
//用户处理BasicOutter的事件委托
@property (nonatomic, weak)NSMutableArray<id<BasicOutterDelegate>>* basicOutterDelegates;
//NSNumber可以转换为ClientTypeEnum
-(NSArray<NSNumber*>*)getMyOnlineDevices;
-(NSArray<NSNumber*>*)getMyOnlineDevicesWithMsgIndex:(uint*)msgIndex;
- (id)init __attribute__((unavailable("Not support")));
@end

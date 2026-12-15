//
//  RapidPassiveEngine.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-7.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "RapidPassiveEngineDelegate.h"
#import "CustomizeHandlerDelegate.h"
#import "IPEndPoint.h"



@class BasicOutter;
@class CustomizeOutter;
@class FileOutter;
@class ContactsOutter;
typedef void (^ResultHandler)(BOOL, id);
@interface RapidPassiveEngine : NSObject


// Summary:
//     该接口用于向服务器发送基本的请求，如获取自己的IP、获取所有在线用户列表等等。（只有Initialize方法调用成功之后，该属性才可正常使用）
@property (nonatomic, readonly, getter = getChannelIsBusy) BOOL channelIsBusy;
// Summary:
//     该接口用于向服务器发送基本的请求，如获取自己的IP、获取所有在线用户列表等等。（只有Initialize方法调用成功之后，该属性才可正常使用）
@property (nonatomic, readonly, getter = getSocketConnected) BOOL connected;
// Summary:
//     该接口用于向服务器发送基本的请求，如获取自己的IP、获取所有在线用户列表等等。（只有Initialize方法调用成功之后，该属性才可正常使用）
@property (nonatomic,copy, readonly) NSString* currentUserID;



//该接口主要响应由客户或服务器发来的byte信息或Query信息
@property (nonatomic, weak)NSMutableArray<id<CustomizeHandlerDelegate>>* customizeHandlers;
//
// Summary:
//     每隔多长时间（秒）发送一次心跳消息。如果小于等于0，表示不发送定时心跳。默认值为10秒。（如果要set该属性，则必须在调用Initialize方法之前设置才有效。）
@property (nonatomic, setter = setHeartBeatSpanInSecs:) int heartBeatSpanInSecs;
//
// Summary:
//     系统标志。引擎在初始化时会提交给服务器验证客户端是否是正确的系统。（如果要set该属性，则必须在调用Initialize方法之前设置才有效。）
@property (nonatomic, copy) NSString* systemToken;
//
// Summary:
//     当通过ICustomizeInfoOutter.Query方法进行同步调用时，等待回复的最长时间。如果小于等于0，表示一直阻塞调用线程直到等到回复为止。默认值为30秒。（如果要set该属性，则必须在调用Initialize方法之前设置才有效。）
@property (nonatomic, setter=setTimeOutValue:, getter=getTimeOutValue) int waitResponseTimeOutInSecs;

//
// Summary:
//     掉线后，是否自动重连。（如果要set该属性，则必须在调用Initialize方法之前设置才有效。）
@property(nonatomic)BOOL autoReconnect;
// Summary:
//     当前引擎所连接的服务器的地址。
@property (nonatomic, readonly, getter = getServerAddress)IPEndPoint *serverAddress;
//
// Summary:
//      用来处理RapidEngine的事件委托
@property (nonatomic, weak)NSMutableArray<id<RapidPassiveEngineDelegate>>* rapidEngineDelegates;

// Summary:
//     该接口用于向服务器发送基本的请求，如获取自己的IP、获取所有在线用户列表等等。（只有Initialize方法调用成功之后，该属性才可正常使用）
@property (nonatomic, strong, readonly) BasicOutter *basicOutter;
// Summary:
//     该接口用于向服务器发送基本的请求，如获取自己的IP、获取所有在线用户列表等等。（只有Initialize方法调用成功之后，该属性才可正常使用）
@property (nonatomic, strong, readonly) CustomizeOutter *customizeOutter;


@property (nonatomic, strong, readonly) FileOutter *fileOutter;

@property (nonatomic, strong, readonly) ContactsOutter *contactsOutter;

@property (nonatomic, readonly)ClientTypeEnum currentClientType;

//设置socket在应用进入后台之后也保持连接, 默认为false
@property (nonatomic)BOOL enableBackgroundAlive;
//
// Summary:
//     完成客户端引擎的初始化，与服务器建立TCP连接，连接成功后立即验证用户密码。如果连接失败，则抛出异常。
//
// Parameters:
//   userID:
//     当前登录的用户ID，由数字和字母组成，最大长度为10
//
//   logonPassword:
//     用户登陆密码。
//
//   serverIP:
//     服务器的IP地址
//
//   serverPort:
//     服务器的端口
//
//   customizeHandler:
//     自定义处理器，用于处理服务器或其它用户发送过来的消息
- (LogonResponse *) initializeWithUserID : (NSString *)userID
                            withPassword : (NSString *)logonPassword
                                 toServer: (NSString *)serverIP
                                   toPort: (int)serverPort
                     withCustomizeHanlder: (NSMutableArray<id<CustomizeHandlerDelegate>>*)theCustomizeHandlers;

- (LogonResponse *)initializeWithUserID:(NSString *)userID withPassword:(NSString *)logonPassword toServer:(NSString *)serverIP toPort:(int)serverPort withCustomizeHanlder:(NSMutableArray<id<CustomizeHandlerDelegate>>*)theCustomizeHandlers withMsgIndex:(uint *)msgIndex;

//
//关闭连接，但是并没有将engine释放
- (void)closeConnection;
//
//将engine的连接关闭，并且释放
- (void)close;

-(void)sendMessageToUser:(NSString *)targetUserID informationType:(int)informationType sendingMsg:(NSData *)msg tagFlag:(NSString *)tag toOtherClientOfMine:(BOOL)otherClientFlag fragmentSize:(int)fragmentSize withMsgIndex:(uint*)msgIndex handler:(ResultHandler)handler handlerTag:(id)handlerTag;
-(void)sendMessageToUser:(NSString *)targetUserID informationType:(int)informationType sendingMsg:(NSData *)msg
                 tagFlag:(NSString *)tag toOtherClientOfMine:(BOOL)otherClientFlag fragmentSize:(int)fragmentSize withMsgIndex:(uint *)msgIndex;
-(void)sendMessageToUser:(NSString *)targetUserID informationType:(int)informationType sendingMsg:(NSData *)msg tagFlag:(NSString *)tag toOtherClientOfMine:(BOOL)otherClientFlag withMsgIndex:(uint*)msgIndex;
-(void)sendMessageToUser:(NSString*)targetUserId clientType: (ClientTypeEnum)targetClientType informationType:(int)informationType sendingMsg:(NSData*)msg tag:(NSString*)tag;
//
// Summary:
//     设置UserID（包括GroupID）的最大长度(不能超过255)。必须在Rapid引擎初始化之前设置才有效。注意，客户端与服务端要统一设置。
+ (void)setMaxLengthOfUserID:(Byte)maxUserIDLength;

//
// Summary:
//     设置消息的最大长度,初始值为102400byte。必须在Rapid引擎初始化之前设置才有效。注意，客户端与服务端要统一设置。
+ (void) setMaxLengthOfMessage:(unsigned long) maxLen;

//
// Summary:
//     打开文本Log开关，日志会记录在当前应用的Document目录，注意这会影响到所有的Engine实例。如果要记录文本日志，请再应用程序已启动就设置，否则会导致日志错误
//engine实例
+ (BOOL)getTXTLogSwitch;
+ (void)setTXTLogSwitch:(BOOL)value;
//打开NSLog的开关，注意这会影响到所有的engine实例
+ (BOOL)getNSLogSwitch;
+ (void)setNSLogSwitch:(BOOL)value;


@end

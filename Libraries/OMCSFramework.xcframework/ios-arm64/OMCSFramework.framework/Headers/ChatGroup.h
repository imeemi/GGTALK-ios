//
//  ChatGroup.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/3/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//


#import <Foundation/Foundation.h>
#import "ChatUnit.h"
#import "PublicMediaEnum.h"
#import "ChatGroupDelegate.h"
#import "ChatUnit.h"
#import "MicrophoneConnectorDelegate.h"
#import "CameraConnectorDelegate.h"

@interface ChatGroup : NSObject
//聊天组类型，如果为语音聊天，则DynamicCameraConnector为NULL
@property (nonatomic, readonly)ESMultimediaChatType chatType;
//聊天组ID
@property(nonatomic, copy, readonly)NSString *groupID;
//自己的Unit对象， 当第一次创建时调用
@property(nonatomic, strong, readonly)ChatUnit *myChatUnit;

//获取组成员的信息
-(ChatUnit *)getMemberWithMemberID : (NSString *)memberID;
//获取组内除自已之外的其他成员信息
-(NSArray<ChatUnit*> *)getOtherMembers;
@property(nonatomic, weak)id<ChatGroupDelegate> chatGroupDelegate;

//这个方法可以调用多次，特别是当gourp的chatType为VideoAndAudioChat时
//当当前chatGroup的chatType是AudioChat时， 函数参数chatType只能为AudioChat，否则抛出异常
//当当前chatGroup的chatType是VideoAndAudioChat，函数参数chatType为AudioChat,将连接音频
//当当前chatGroup的chatType是VideoAndAudioChat，函数参数chatType为VideoAndAudioChat,将连接视频
//-(void)beginConnectToUser:(NSString *)memberUserID withChatType:(ESMultimediaChatType) chatType withAudioConntionDelegate:(NSObject<ConnectorDelegate>*)audioConnectionDelegate withMicrophoneDelegate:(NSObject<MicrophoneConnectorDelegate>*) microphoneDelegate withVideoConnectionDelegate:(NSObject<ConnectorDelegate>*)videoConnectionDelegate withCameraDelegate:(NSObject<CameraConnectorDelegate>*)cameraDelegate;
-(id)init __attribute__((unavailable("not support")));
@end

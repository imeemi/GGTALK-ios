//
//  ContactsOutterDelegate.h
//  ESFramework
//
//  Created by Ping Zhang on 7/22/16.
//  Copyright © 2016 Oray. All rights reserved.
//
#import "EnumTypeList.h"
@protocol ContactsOutterDelegate <NSObject>

@optional
//当联系人上线时触发此事件 contactID:上线的联系人的ID

-(void)contactsDeviceConnected:(NSString*)contactId clientType:(ClientTypeEnum)cType;
//当联系人下线时触发此事件 contactID:下线联系人的ID
-(void)contactsDeviceDisconnected:(NSString*)contactId clientType:(ClientTypeEnum)cType;
-(void)contactsOffline:(NSString*)contactsId;

//当客户端收到广播消息触发此事件 broadcasterID:广播人的ID groupID:在哪个组里面广播 broadcastType:广播消息类型 content:广播消息内容 tag:标签
- (void)broadcastReceivedFromUser:(NSString *)broadcasterID
                   fromClientType:(ClientTypeEnum)cType
                      withGroupID:(NSString *)groupID
                    broadcastType:(NSInteger)broadcastType
                 broadcastContent:(NSData *)content
                          withTag:(NSString *)tag;

@end

//
//  ContactsOutter.h
//  ESFramework
//
//  Created by Ping Zhang on 7/22/16.
//  Copyright © 2016 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ContactsOutterDelegate.h"
#import "BaseOutter.h"
#import "Groupmates.h"
#import "EnumTypeList.h"

@interface ContactsOutter : BaseOutter
- (id)init __attribute__((unavailable("Not support")));
//得到联系人列表，tag表明标签
-(NSArray<NSString *>*)getContactsWithTag:(NSString *)tag;
-(NSArray<NSString *>*)getContactsWithTag:(NSString *)tag WithMsgIndex:(uint *)msgIndex;
//得到所有在线联系人列表 tag表明标签
-(NSArray<NSString *> *)getAllOnlineContactsWithTag:(NSString *)tag;
-(NSArray<NSString *> *)getAllOnlineContactsWithTag:(NSString *)tag withMsgIndex:(uint *)msgIndex;
//contactsOutter的事件处理器器
@property (nonatomic, weak)NSMutableArray<id<ContactsOutterDelegate>>* contactsOutterDelegates;

//根据组ID得到组成员列表, groupID表明组ID
-(Groupmates *)getGroupMembersInGroup:(NSString *)groupID;
-(Groupmates *)getGroupMembersInGroup:(NSString *)groupID withMsgIndex:(uint *)msgIndex;


//广播消息到组，groupID组ID， broadcastType：光爆消息类型 content：广播消息内容 action:标识符，指示当服务器通道繁忙时，消息怎么处理
-(void)broadcastToGroup:(NSString *)groupID broadcastType:(int)broadcastType withContent:(NSData *)content withActionIndicator:(ActionTypeOnChannelIsBusy)action withTag:(NSString *)tag;

-(void)broadcastToGroup:(NSString *)groupID broadcastType:(int)broadcastType withContent:(NSData *)content withActionIndicator:(ActionTypeOnChannelIsBusy)action withTag:(NSString*)tag withMsgIndex:(uint *)msgIndex;


//广播大数据块到组。groupID：组ID broadcastType:广播消息类型 blobContent:广播的大数据内容 tag:标签 fragmentSize:大数据分块大小
-(void)broadcastBlobToGroup:(NSString *)groupID broadcastType:(int)broadcastType blobData:(NSData *)blobContent withTag:(NSString *)tag fragmentSize:(uint)fragmentSize;


-(void)broadcastBlobToGroup:(NSString *)groupID broadcastType:(int)broadcastType blobData:(NSData *)blobContent withTag:(NSString *)tag fragmentSize:(uint)fragmentSize withMsgIndex:(uint *)msgIndex;

-(void)broadcastBlobToGroup:(NSString*)groupID broadcastType:(int)broadcastType blobData:(NSData*)blobContent witTag:(NSString*)tag fragmentSize:(uint)fragmentSize resultHandler:(ResultHandler)handler handlerTag:(id)handlerTag withMsgIndex:(uint *)msgIndex;

@end

//
//  ChatGroupEntrance.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/3/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//



#import <Foundation/Foundation.h>
#import "PublicMediaEnum.h"
#import "ChatGroup.h"
#import "PublicMediaEnum.h"
@interface ChatGroupEntrance : NSObject
//离开聊天组，如果掉线也会自动从聊天组中退出
//chatType: 聊天类型
//chatGroupID: 目标组ID
-(void)exit:(ESMultimediaChatType) chatType fromGroup:(NSString *)chatGroupID;
//加入某个聊天组， 如果目标组不存在，则将自动创建目标组
//chatType:聊天类型
//chatGroupID：目标组ID
-(ChatGroup *)joinWithType:(ESMultimediaChatType)chatType toGroup:(NSString *)chatGroupID;
-(id)init __attribute__((unavailable("not support")));
@end

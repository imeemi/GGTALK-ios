//
//  ClientOutter.h
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BaseGlobalCache.h"
#import <ESFramework_M/ESFramework_M.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>

@protocol IOrayUser;
@protocol IOrayGroup;
@protocol IOrayOrgItem;
@protocol IClientOutter;
@protocol IBridge4Client;
@class BaseGlobalCache;
@class TalkBaseInfoTypes;
@protocol ITalkBaseHelper;
@protocol IChatRecordPersister;
@protocol IClientOutterDelegate;
@interface ClientOutter<__covariant TUser : NSObject<IOrayUser>*, __covariant TGroup : NSObject<IOrayGroup>*, __covariant TOrg : NSObject<IOrayOrgItem>*> : NSObject<IClientOutter, IBridge4Client>
{
    BaseGlobalCache<TUser, TGroup, TOrg>* _clientGlobalCache;
    RapidPassiveEngine *_rapidEngine;
    TalkBaseInfoTypes *_talkBaseinfoTypes;
    id<ITalkBaseHelper> _talkBaseHelper;
    id<IChatRecordPersister> _localChatRecordPersister;
}
@property(nonatomic, strong)NSMutableArray<NSObject<IClientOutterDelegate>*>* delegates;
-(id)initWithEngine:(RapidPassiveEngine *)engine witchCache:(BaseGlobalCache<TUser, TGroup, TOrg>*)cache recordPersister:(id<IChatRecordPersister>)persister infoType:(TalkBaseInfoTypes *)infoTypes talkHelper:(id<ITalkBaseHelper>)helper;
@end

//
//  ResourceCenter.h
//  OrayTalk
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ESFramework_M/ESFramework_M.h>
#import <TalkBase/ClientGlobalCache.h>
#import "ClientHandler.h"

#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
@protocol IClientOutter;
@protocol IOrayTalkUnitInfoProvider;
@protocol IChatRecordGetter;
@protocol ITalkBaseHelper;
@protocol IChatRecordPersister;
@protocol IChatFormViewController;
typedef NS_ENUM(int, OrayTalkUserFunctionState);
@class RecentListViewControllerNotify;
@interface ResourceCenter<__covariant TUser : NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg : NSObject<IOrayTalkOrgItem>*> : NSObject
{
    @private
    RapidPassiveEngine *_rapidEngine;
    ClientGlobalCache<TUser, TGroup, TOrg> * _clientGlobalCache;
    TalkBaseInfoTypes* _talkBaseInfoTypes;
    NSObject<IClientOutter>* _clientOutter;
    NSObject<IOrayTalkUnitInfoProvider>* _unitInfoProvider;
    NSObject<IChatRecordGetter>* _remoteChatRecordGetter;
    NSObject<IChatRecordPersister>* _localChatRecordPersister;
    ClientHandler *_clientHandler;
    NSObject<ITalkBaseHelper>* _talkBaseHelper;
    NSObject<IChatFormViewController>* _chatViewController;
    OrayTalkUserFunctionState userFunctionState;
}
@property(nonatomic, strong, readonly)NSObject<IClientOutter>* clientOutter;
@property(nonatomic)OrayTalkUserFunctionState userFunctionState;
@property(nonatomic, strong, readonly)RapidPassiveEngine* rapidPassiveEngine;
@property(nonatomic, strong, readonly)TalkBaseInfoTypes* talkBaseInfoTypes;
@property(nonatomic, copy, readonly)NSString* currentUserID;
@property(nonatomic, readonly)BOOL connected;
@property(nonatomic, strong, readonly)NSObject<IChatRecordPersister>* localChatRecordPersister;
@property(nonatomic, strong, readonly)NSObject<IChatRecordGetter>* remoteChatRecordGetter;
@property(nonatomic, strong, readonly)ClientGlobalCache<TUser, TGroup, TOrg>* clientGlobalCache;
@property(nonatomic, strong, readonly)ClientHandler<TUser, TGroup, TOrg>* taskBaseHandler;
@property(nonatomic, strong, readonly)NSObject<IOrayTalkUnitInfoProvider>* unitInfoProvider;
@property(nonatomic, strong, readonly)NSObject<ITalkBaseHelper>* talkBaseHelper;
@property(nonatomic, strong, readonly)NSObject<IChatFormViewController>* chatViewController;
@property(nonatomic, strong, readonly)RecentListViewControllerNotify* recentListViewControllerNotify;
-(id)init;
-(void)initialize:(RapidPassiveEngine *)engine withHelper:(NSObject<ITalkBaseHelper>*)helper withTypes:(TalkBaseInfoTypes *)types unitInfoProvider:(NSObject<IOrayTalkUnitInfoProvider>*)provider chatRecordGetter:(NSObject<IChatRecordGetter>*)remote listViewNotify:(RecentListViewControllerNotify*)notify viewController:(NSObject<IChatFormViewController>*)controller callback:(void(^)())callback;
-(NSArray<TUser>*)searchUser:(NSString *)idOrName;
-(NSArray<TUser>*)searchGroup:(NSString*)idOrName;

+(void)orayTalkUIAppearance:(BOOL)defaultStyle;
@end

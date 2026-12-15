//
//  BaseGlobalCache.h
//  OrayTalk
//
//  Created by Ping Zhang on 15/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <TalkBase/OrganizationManager.h>
#import "UserLocalPersistence.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkCommon/TalkCommon-Swift.h>
@class OrayTalkRecentEntity;
@class OrayTalkContactRTData;
@protocol UnhandleMessageBoxDelegate;
@protocol IUnitTypeRecognizer;
@protocol IOrayTalkUser;
@protocol IOrayTalkGroup;
@protocol IOrayTalkOrgItem;
@protocol IOrayTalkUnit;
@protocol BaseGlobalCacheDelegate;
@interface BaseGlobalCache<__covariant TUser : NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg : NSObject<IOrayTalkOrgItem>*> : NSObject<BaseGlobalCacheDelegate, UnhandleMessageBoxDelegate>
{
    @private
    int _pageSize4LoadFriends;
    ObjectManager<NSString*, TUser>* _userManager;
    ObjectManager<NSString*, TGroup>* _groupManager;
    OrganizationManager<TOrg>* _organizationManager;
    UserLocalPersistence *_originUserLocalPersistence;
    id<IUnitTypeRecognizer> _unitTypeRecognizer;
    NSObject<IOrayTalkUser>* _currentUser;
    NSMutableArray<NSString *>* _quickAnswerList;
    NSLock *_recentListLocker;
    NSLock *_countLocker;
}
@property(nonatomic, readonly)NSUInteger friendAddCount;
@property(nonatomic, readonly)NSUInteger groupApplyCount;
@property(nonatomic, readonly)UserLocalPersistence* originUserLocalPersistence;
-(NSUInteger)pushGroupApplyCount:(GroupRequestContract*)message;
-(void)getSpeakerOut:(id<IOrayTalkUser>*)speaker withAudienceOut:(id<IOrayTalkUnit>*)audienceUnit fromSpeakerId:(NSString*)speakerId fromAudienceId:(NSString*)audienceId userFlag:(BOOL)isUser;
-(void)clearGroupApply;
-(NSUInteger)increaseFriendAddCount:(NSUInteger)value;
-(void)resetFriendAddCount;

/// <summary>
/// 组织节点下是否有用户（直接下级）？
/// </summary>
-(BOOL)hasUserInOrg:(NSString*)orgID;
-(void)onSomeoneQuitGroup:(NSString *)groupID userID:(NSString*)userID;
-(void)onUsersRemovedFromGroup:(NSString *)groupID operatorID:(NSString *)operatorID guestsList:(NSArray<NSString*>*)guests;
-(void)onUsersPulledIntoGroup:(NSString *)groupID operatorID:(NSString *)operationID guestsList:(NSArray<NSString*>*)guests;
-(void)onSomeoneJoinGroup:(NSString *)groupID userID:(NSString *)userID;
-(void)onGroupDeleted:(NSObject<IOrayTalkGroup>*)group byOperator:(NSString *)operatorID;
-(void)onGroupInfoChanged:(NSString *)groupID byOperator:(NSString *)operatorID;
-(void)removeGroupByID:(NSString *)groupID;
-(void)removeGroupByID:(NSString *)groupId operator:(NSString*)operatorId;
-(void)quitGroupById:(NSString*)groupId;
-(NSObject<IOrayTalkGroup>*)getGroupByID:(NSString *)groupID;
-(NSArray<NSObject<IOrayTalkGroup>*>*)getAllGroups;
-(void)onCreateGroup:(id<IOrayTalkGroup>)group;
-(void)removeFriend:(NSString *)friendID;
-(void)onRemoveFriend:(NSString *)friendID;
-(NSArray<OrayTalkRecentEntity*>*)getRecentList;
-(OrayTalkRecentEntity*)getRecentEntityById:(NSString*)unitId unitType:(OrayTalkUnitType)type NS_SWIFT_NAME(getRecentEntityBy(unitId:unitType:));
-(void)removeRecentItemById:(NSString*)recentItemId;
/// <summary>
/// 添加好友通过后，调用此方法将其加入缓存。（将触发AddFriendSucceed事件）
/// </summary>
/// <param name="user"></param>
-(void)addFriend:(id<IOrayTalkUser>)user;
/// <summary>
/// 将预添加的Unit从缓存中移除。（可能是添加好友或加入组没有通过申请）
/// </summary>
-(void)cancelPrepairUnit:(id<IOrayTalkUnit>)unit;
/// <summary>
/// 提前将Unit的资料加到缓存中。如果缓存中已经存在，则返回false。
/// </summary>
-(BOOL)prepairUnit:(id<IOrayTalkUnit>)unit;
/// <summary>
/// 当User（包括自己）的信息【非框架字段、即属于扩展的业务字段】已经被修改时，调用此方法，可以触发UserInfoChanged事件。
/// </summary>
-(void)springUserInfoChangedEventByID:(NSString *)userID;
/// <summary>
/// 被别人添加为好友。（将触发FriendAdded事件）
/// </summary>
-(void)onFriendAdded:(id<IOrayTalkUser>)friendUser;
-(void)onUserDeletedWithUserID:(NSString *)userID byOperator:(NSString *)operatorID;
-(void)onSomeoneRegistered:(id<IOrayTalkUser>)user;
-(void)changeUnitCommentNameByUnitID:(NSString *)unitID toCommentName:(NSString *)commentName;
-(void)changeUserStatusByID:(NSString *)userID toStatus:(OrayTalkUserStatus)status;
-(BOOL)isUserInCacheUsingUserID:(NSString *)userID;
-(NSString *)getUserNameByID:(NSString*)userID;
-(NSArray<NSString*>*)getAllUserID;
-(void)setAllUserOffline;
-(NSArray<id<IOrayTalkUser>>*)searchUserInCache:(NSString *)idOrName;
-(NSArray<id<IOrayTalkGroup>>*)searchGroupInCache:(NSString*)idOrName;
-(NSArray<id<IOrayTalkUser>> *)getAllUser;

@property(nonatomic, strong, readonly)TUser currentUser;
@property(nonatomic, strong, readonly)OrganizationManager<TOrg>* organizationManager;
@property(nonatomic, strong , readonly)NSMutableArray<NSString *>* quickAnswerList;
@property(nonatomic, strong)NSMutableArray<id<BaseGlobalCacheDelegate>>* baseGlobalCacheDelegates;
-(TGroup)doGetGroupByID:(NSString *)groupID;
-(TUser)doGetUserByID:(NSString*)userID;
-(TUser)getUserByID:(NSString *)userID;

-(NSMutableArray<TGroup>*)doGetMyGroups;
-(NSMutableArray<TGroup>*)doGetSomeGroupsByIDs:(NSArray<NSString*>*)groupIDList;
-(OrayTalkContactRTData *)doGetContactsRTDatas;
-(NSMutableArray<TUser>*)doGetSomeUsersByIDs:(NSArray<NSString*>*)userIDList;
-(NSMutableArray<TUser>*)doGetAllContacts;//好友，包括组友
-(NSMutableArray<NSString*>*)doGetAllContactIDs;
-(OrganizationManager<TOrg>*)doGetNewerOrganizationByVer:(int)currentOrgVersion;
-(void)startRefreshFriendInfo:(void(^)(void))finishBlock;
-(void)initializeByCurrentUserID:(NSString*)userID unitTypeRecognizer:(id<IUnitTypeRecognizer>)reco;
-(void)saveUserLocalCache;
-(NSObject<IOrayTalkUnit>*)getUnitExistedByID:(NSString *)idValue;
-(NSObject<IOrayTalkUnit>*)getUnitByID:(NSString *)idValue;
-(void)manualSyncUserBaseInfoUsingUser:(id<IOrayTalkUser>)userNewVersion;
-(void)updateHeadImageForUser:(NSString *)userID index:(int)defaultHeadImageIndex imageData:(NSData *)customizedHeadImage version:(int)userLatestVersion;
-(void)updateUserBaseInfoByID:(NSString *)userID name:(NSString *)name signature:(NSString *)signature orgID:(NSString *)orgID version:(int)userLatestVersion;
-(void)updateUserBusinessInfoByID:(NSString *)userID info:(NSDictionary<NSString*, NSData*>*)businessInfo version:(int)latestVersion;

-(void)addFriendCatalogChanged:(NSString *)catalog;
-(void)moveFriendCatalogChanged:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog;
@end

//
//  BaseGlobalCache.h
//
//  Created by Ping Zhang on 15/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <TalkBase/OrganizationManager.h>
#import "UserLocalPersistence.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkCommon/TalkCommon-Swift.h>
@class OrayRecentEntity;
@class GGTalkContactRTData;
@protocol UnhandleMessageBoxDelegate;
@protocol IUnitTypeRecognizer;
@protocol IOrayUser;
@protocol IOrayGroup;
@protocol IOrayOrgItem;
@protocol IOrayUnit;
@protocol BaseGlobalCacheDelegate;
@interface BaseGlobalCache<__covariant TUser : NSObject<IOrayUser>*, __covariant TGroup : NSObject<IOrayGroup>*, __covariant TOrg : NSObject<IOrayOrgItem>*> : NSObject<BaseGlobalCacheDelegate, UnhandleMessageBoxDelegate>
{
    @private
    int _pageSize4LoadFriends;
    ObjectManager<NSString*, TUser>* _userManager;
    ObjectManager<NSString*, TGroup>* _groupManager;
    OrganizationManager<TOrg>* _organizationManager;
    UserLocalPersistence *_originUserLocalPersistence;
    id<IUnitTypeRecognizer> _unitTypeRecognizer;
    NSObject<IOrayUser>* _currentUser;
    NSMutableArray<NSString *>* _quickAnswerList;
    NSLock *_recentListLocker;
    NSLock *_countLocker;
}
@property(nonatomic, readonly)NSUInteger friendAddCount;
@property(nonatomic, readonly)NSUInteger groupApplyCount;
@property(nonatomic, readonly)UserLocalPersistence* originUserLocalPersistence;
-(NSUInteger)pushGroupApplyCount:(GroupRequestContract*)message;
-(void)getSpeakerOut:(id<IOrayUser>*)speaker withAudienceOut:(id<IOrayUnit>*)audienceUnit fromSpeakerId:(NSString*)speakerId fromAudienceId:(NSString*)audienceId userFlag:(BOOL)isUser;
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
-(void)onGroupDeleted:(NSObject<IOrayGroup>*)group byOperator:(NSString *)operatorID;
-(void)onGroupInfoChanged:(NSString *)groupID byOperator:(NSString *)operatorID;
-(void)removeGroupByID:(NSString *)groupID;
-(void)removeGroupByID:(NSString *)groupId operator:(NSString*)operatorId;
-(void)quitGroupById:(NSString*)groupId;
-(NSObject<IOrayGroup>*)getGroupByID:(NSString *)groupID;
-(NSArray<NSObject<IOrayGroup>*>*)getAllGroups;
-(void)onCreateGroup:(id<IOrayGroup>)group;
-(void)removeFriend:(NSString *)friendID;
-(void)onRemoveFriend:(NSString *)friendID;
-(NSArray<OrayRecentEntity*>*)getRecentList;
-(OrayRecentEntity*)getRecentEntityById:(NSString*)unitId unitType:(OrayUnitType)type NS_SWIFT_NAME(getRecentEntityBy(unitId:unitType:));
-(void)removeRecentItemById:(NSString*)recentItemId;
/// <summary>
/// 添加好友通过后，调用此方法将其加入缓存。（将触发AddFriendSucceed事件）
/// </summary>
/// <param name="user"></param>
-(void)addFriend:(id<IOrayUser>)user;
/// <summary>
/// 将预添加的Unit从缓存中移除。（可能是添加好友或加入组没有通过申请）
/// </summary>
-(void)cancelPrepairUnit:(id<IOrayUnit>)unit;
/// <summary>
/// 提前将Unit的资料加到缓存中。如果缓存中已经存在，则返回false。
/// </summary>
-(BOOL)prepairUnit:(id<IOrayUnit>)unit;
/// <summary>
/// 当User（包括自己）的信息【非框架字段、即属于扩展的业务字段】已经被修改时，调用此方法，可以触发UserInfoChanged事件。
/// </summary>
-(void)springUserInfoChangedEventByID:(NSString *)userID;
/// <summary>
/// 被别人添加为好友。（将触发FriendAdded事件）
/// </summary>
-(void)onFriendAdded:(id<IOrayUser>)friendUser;
-(void)onUserDeletedWithUserID:(NSString *)userID byOperator:(NSString *)operatorID;
-(void)onSomeoneRegistered:(id<IOrayUser>)user;
-(void)changeUnitCommentNameByUnitID:(NSString *)unitID toCommentName:(NSString *)commentName;
-(void)changeUserStatusByID:(NSString *)userID toStatus:(OrayUserStatus)status;
-(BOOL)isUserInCacheUsingUserID:(NSString *)userID;
-(NSString *)getUserNameByID:(NSString*)userID;
-(NSArray<NSString*>*)getAllUserID;
-(void)setAllUserOffline;
-(NSArray<id<IOrayUser>>*)searchUserInCache:(NSString *)idOrName;
-(NSArray<id<IOrayGroup>>*)searchGroupInCache:(NSString*)idOrName;
-(NSArray<id<IOrayUser>> *)getAllUser;

@property(nonatomic, strong, readonly)TUser currentUser;
@property(nonatomic, strong, readonly)OrganizationManager<TOrg>* organizationManager;
@property(nonatomic, strong , readonly)NSMutableArray<NSString *>* quickAnswerList;
@property(nonatomic, strong)NSMutableArray<id<BaseGlobalCacheDelegate>>* baseGlobalCacheDelegates;
-(TGroup)doGetGroupByID:(NSString *)groupID;
-(TUser)doGetUserByID:(NSString*)userID;
-(TUser)getUserByID:(NSString *)userID;

-(NSMutableArray<TGroup>*)doGetMyGroups;
-(NSMutableArray<TGroup>*)doGetSomeGroupsByIDs:(NSArray<NSString*>*)groupIDList;
-(GGTalkContactRTData *)doGetContactsRTDatas;
-(NSMutableArray<TUser>*)doGetSomeUsersByIDs:(NSArray<NSString*>*)userIDList;
-(NSMutableArray<TUser>*)doGetAllContacts;//好友，包括组友
-(NSMutableArray<NSString*>*)doGetAllContactIDs;
-(OrganizationManager<TOrg>*)doGetNewerOrganizationByVer:(int)currentOrgVersion;
-(void)startRefreshFriendInfo:(void(^)(void))finishBlock;
-(void)initializeByCurrentUserID:(NSString*)userID unitTypeRecognizer:(id<IUnitTypeRecognizer>)reco;
-(void)saveUserLocalCache;
-(NSObject<IOrayUnit>*)getUnitExistedByID:(NSString *)idValue;
-(NSObject<IOrayUnit>*)getUnitByID:(NSString *)idValue;
-(void)manualSyncUserBaseInfoUsingUser:(id<IOrayUser>)userNewVersion;
-(void)updateHeadImageForUser:(NSString *)userID index:(int)defaultHeadImageIndex imageData:(NSData *)customizedHeadImage version:(int)userLatestVersion;
-(void)updateUserBaseInfoByID:(NSString *)userID name:(NSString *)name signature:(NSString *)signature orgID:(NSString *)orgID version:(int)userLatestVersion;
-(void)updateUserBusinessInfoByID:(NSString *)userID info:(NSDictionary<NSString*, NSData*>*)businessInfo version:(int)latestVersion;

-(void)addFriendCatalogChanged:(NSString *)catalog;
-(void)moveFriendCatalogChanged:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog;
@end

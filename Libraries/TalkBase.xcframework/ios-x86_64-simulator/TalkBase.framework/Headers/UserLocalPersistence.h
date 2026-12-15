//
//  UserLocalPersistence.h
//  OrayTalk
//
//  Created by Ping Zhang on 17/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
//#import "OrayTalkCommon.h"
#import "OrganizationBag.h"
@class LogonUsersList;
@class OrayTalkRecentEntity;
@protocol IOrayTalkOrgItem;
@protocol IOrayTalkUser;
@protocol IOrayTalkGroup;
@class GroupRequestContract;
@interface UserLocalPersistence<__covariant TUser : id<IOrayTalkUser>, __covariant TGroup : id<IOrayTalkGroup>, __covariant TOrg : id<IOrayTalkOrgItem>> : NSObject<NSCoding>
{
    @private
    NSMutableArray<TUser>* _friendList;
    NSMutableArray<TGroup>* _groupList;
    NSMutableArray<OrayTalkRecentEntity*>* _recentList;
    NSMutableArray<GroupRequestContract*>* _groupRequestMessageList;
    NSUInteger _friendAddCount;
    NSMutableArray<NSString*>* _quickAnswerList;
    OrganizationBag<TOrg>* _organization;
    //NSManagedObjectContext *_context;
    NSString* _currentUserID;
    NSLock* _recentMessageCountLocker;
    NSUInteger _recentMessagesCount;
    
}
@property(nonatomic, strong)NSMutableArray<TUser>* friendList;
@property(nonatomic, strong)NSMutableArray<TGroup>* groupList;
@property(nonatomic, strong)OrganizationBag<TOrg>* organization;
@property(nonatomic, strong)NSMutableArray<OrayTalkRecentEntity*>* recentList;
@property(class, nonatomic, readonly, strong)LogonUsersList* logonUserList;
@property(nonatomic, strong)NSMutableArray<NSString*>* quickAnswerList;
@property(nonatomic, readonly)NSUInteger recentMessagesCount;
@property(nonatomic, strong)NSMutableArray<GroupRequestContract*>* groupRequestMessageList;
@property(nonatomic)NSUInteger friendAddCount;


+(id)loadFromLocalDbByCurrentUserID:(NSString *)userID;
//+(void)saveLoginUserList:(LogonUsersList*)userList;
-(void)save;
-(id)initWithUser:(NSString*)uID friends:(NSArray<TUser> *)friends withGroup:(NSArray<TGroup>*)groups withRecents:(NSArray<OrayTalkRecentEntity*>*)recents withQuichAnswers:(NSArray<NSString*>*)quickAnswers withOrgBag:(OrganizationBag<TOrg> *)org friendAddCount:(NSUInteger)count groupRequestMsg:(NSMutableArray<GroupRequestContract*>*)groupRequestList;
-(void)increaseRecentMessageCount:(NSUInteger)count;
-(void)decreaseRecentMessageCount:(NSUInteger)count;
@end

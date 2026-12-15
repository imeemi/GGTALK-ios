//
//  UserLocalPersistence.h
//
//  Created by Ping Zhang on 17/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "OrganizationBag.h"
@class LogonUsersList;
@class OrayRecentEntity;
@protocol IOrayOrgItem;
@protocol IOrayUser;
@protocol IOrayGroup;
@class GroupRequestContract;
@interface UserLocalPersistence<__covariant TUser : id<IOrayUser>, __covariant TGroup : id<IOrayGroup>, __covariant TOrg : id<IOrayOrgItem>> : NSObject<NSCoding>
{
    @private
    NSMutableArray<TUser>* _friendList;
    NSMutableArray<TGroup>* _groupList;
    NSMutableArray<OrayRecentEntity*>* _recentList;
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
@property(nonatomic, strong)NSMutableArray<OrayRecentEntity*>* recentList;
@property(class, nonatomic, readonly, strong)LogonUsersList* logonUserList;
@property(nonatomic, strong)NSMutableArray<NSString*>* quickAnswerList;
@property(nonatomic, readonly)NSUInteger recentMessagesCount;
@property(nonatomic, strong)NSMutableArray<GroupRequestContract*>* groupRequestMessageList;
@property(nonatomic)NSUInteger friendAddCount;


+(id)loadFromLocalDbByCurrentUserID:(NSString *)userID;
//+(void)saveLoginUserList:(LogonUsersList*)userList;
-(void)save;
-(id)initWithUser:(NSString*)uID friends:(NSArray<TUser> *)friends withGroup:(NSArray<TGroup>*)groups withRecents:(NSArray<OrayRecentEntity*>*)recents withQuichAnswers:(NSArray<NSString*>*)quickAnswers withOrgBag:(OrganizationBag<TOrg> *)org friendAddCount:(NSUInteger)count groupRequestMsg:(NSMutableArray<GroupRequestContract*>*)groupRequestList;
-(void)increaseRecentMessageCount:(NSUInteger)count;
-(void)decreaseRecentMessageCount:(NSUInteger)count;
@end

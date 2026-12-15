//
//  BaseGlobalCache.m
//
//  Created by Ping Zhang on 15/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "BaseGlobalCache.h"
#import <TalkBase/TalkBase-Swift.h>

@implementation BaseGlobalCache
@synthesize currentUser = _currentUser;
@synthesize organizationManager = _organizationManager;
@synthesize quickAnswerList = _quickAnswerList;
@synthesize baseGlobalCacheDelegates;
@synthesize originUserLocalPersistence = _originUserLocalPersistence;
-(NSUInteger)groupApplyCount {
    NSUInteger result = 0;
    [_countLocker lock];
    result = _originUserLocalPersistence.groupRequestMessageList.count;
    [_countLocker unlock];
    
    return result;
}
-(NSUInteger)friendAddCount {
    NSUInteger result = 0;
    [_countLocker lock];
    result = _originUserLocalPersistence.friendAddCount;
    [_countLocker unlock];
    
    return result;
}
-(void)getSpeakerOut:(id<IOrayUser>*)speaker withAudienceOut:(id<IOrayUnit>*)audienceUnit fromSpeakerId:(NSString*)speakerId fromAudienceId:(NSString*)audienceId userFlag:(BOOL)isUser {
    if (isUser) {
        if([speakerId isEqualToString:self.currentUser.ID] && [audienceId isEqualToString:self.currentUser.ID]) {
            *speaker = [self getUserByID:speakerId];
            *audienceUnit = [self getUserByID:audienceId];
        }
        else {
            if([speakerId isEqualToString:self.currentUser.ID]) {
                *speaker = [self getUserByID:speakerId];
                *audienceUnit = [self getUserByID:audienceId];
            }
            else {
                *speaker = [self getUserByID:speakerId];
                *audienceUnit = [self getUserByID:speakerId];
            }
        }
    }
    else {
        *speaker = [self getUserByID:speakerId];
        *audienceUnit = [self getUnitByID:audienceId];
    }
}
-(NSUInteger)pushGroupApplyCount:(GroupRequestContract*)message {
    NSUInteger result = 0;
    [_countLocker lock];
    
    if(_originUserLocalPersistence.groupRequestMessageList) {
        NSPredicate* predicate = [NSPredicate predicateWithFormat:@"%K == %@ and %K == %@",GroupRequestContract.FIELD_NAME_REQUESTID, message.requestId, GroupRequestContract.FIELD_NAME_GROUPIDREQUESTED, message.groupIdRequested];
        NSArray<GroupRequestContract*>* searchResult = [_originUserLocalPersistence.groupRequestMessageList filteredArrayUsingPredicate:predicate];
        if (searchResult.count > 0) {
            searchResult[0].requestDate = message.requestDate;
        }
        else {
            [_originUserLocalPersistence.groupRequestMessageList addObject:message];
        }
    }
    else {
        _originUserLocalPersistence.groupRequestMessageList = [NSMutableArray new];
        [_originUserLocalPersistence.groupRequestMessageList addObject:message];
    }
    result = _originUserLocalPersistence.groupRequestMessageList.count;
    [_countLocker unlock];
    return result;
}
-(NSUInteger)increaseFriendAddCount:(NSUInteger)value {
    NSUInteger result = 0;
    [_countLocker lock];
    _originUserLocalPersistence.friendAddCount += value;
    result = _originUserLocalPersistence.friendAddCount;
    [_countLocker unlock];
    return result;
}
-(void)clearGroupApply {
    [_countLocker lock];
    [_originUserLocalPersistence.groupRequestMessageList removeAllObjects];
    [_countLocker unlock];
}
-(void)resetFriendAddCount {
    [_countLocker lock];
    _originUserLocalPersistence.friendAddCount = 0;
    [_countLocker unlock];
}
-(BOOL)hasUserInOrg:(NSString *)orgID
{
    for (id<IOrayUser> user in [_userManager getAllReadonly]) {
        if([user.orgId isEqualToString:orgID])
            return YES;
    }
    
    return NO;
}

-(OrayRecentEntity*)getRecentEntityById:(NSString *)unitId unitType:(OrayUnitType)type{
    OrayRecentEntity* result = nil;
    
    [_recentListLocker lock];
    if (_originUserLocalPersistence != nil && _originUserLocalPersistence.recentList != nil) {
        NSPredicate* predicate = [NSPredicate predicateWithFormat:@"%K == %@ && %K == %d",OrayRecentEntity.FIELDNAME_UNITID, unitId,OrayRecentEntity.FIELDNAME_UNIT_TYPE, type];
        NSArray* filterResult = [_originUserLocalPersistence.recentList filteredArrayUsingPredicate:predicate];
        if(filterResult.count > 0) {
            result = [filterResult firstObject];
            [_originUserLocalPersistence.recentList removeObject:result];
        }
        else {
            result = [[OrayRecentEntity alloc]initWithUnitID:unitId withTime:[NSDate new] withUnitType:type];
        }
    }
    else {
        
        _originUserLocalPersistence = [[UserLocalPersistence alloc]initWithUser:self.currentUser friends:[[NSMutableArray alloc]init] withGroup:[NSMutableArray new] withRecents:[NSMutableArray new] withQuichAnswers:[NSMutableArray new] withOrgBag:[[OrganizationBag alloc]init] friendAddCount:0 groupRequestMsg:[NSMutableArray new]];
        
        result = [[OrayRecentEntity alloc]initWithUnitID:unitId withTime:[NSDate new] withUnitType:type];
    }
    [_originUserLocalPersistence.recentList insertObject:result atIndex:0];
    [_recentListLocker unlock];
    result.cachedMessageBox.delegate = self;
    return result;
}

-(void)messageCountDecreasedWithCountNumber:(NSUInteger)countNumber {
    [_originUserLocalPersistence decreaseRecentMessageCount:countNumber];
}

-(void)messageCountIncreasedWithCountNumber:(NSUInteger)countNumber {
    [_originUserLocalPersistence increaseRecentMessageCount:countNumber];
}
-(NSArray<OrayRecentEntity*>*)getRecentList
{
    [_recentListLocker lock];
    if(_originUserLocalPersistence == nil || _originUserLocalPersistence.recentList == nil)
    {
        [_recentListLocker unlock];
        return [NSMutableArray new];
    }
    [_recentListLocker unlock];
    NSMutableArray* arr = [NSMutableArray arrayWithArray:_originUserLocalPersistence.recentList];
    [arr sortUsingComparator:^NSComparisonResult(OrayRecentEntity* obj1, OrayRecentEntity* obj2) {
        if( [obj1.occureTime compare:obj2.occureTime] == NSOrderedAscending) {
            return NSOrderedDescending;
        }
        else if ([obj1.occureTime compare:obj2.occureTime] == NSOrderedDescending) {
            return NSOrderedAscending;
        }
        else {
            return NSOrderedSame;
        }
    }];
    return arr;
}
-(void)removeRecentItemById:(NSString*)recentItemId
{
    [_recentListLocker lock];
    if(_originUserLocalPersistence == nil || _originUserLocalPersistence.recentList == nil)
    {
        [_recentListLocker unlock];
        return;
    }
    
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"%K == %@",OrayRecentEntity.FIELDNAME_UNITID, recentItemId];
    
    
    NSArray* result = [_originUserLocalPersistence.recentList filteredArrayUsingPredicate:predicate];
    
    if(result.count > 0)
    {
        [_originUserLocalPersistence.recentList removeObjectsInArray:result];
    }
    [_recentListLocker unlock];
}


-(void)onSomeoneQuitGroup:(NSString *)groupID userID:(NSString *)userID
{
    id<IOrayGroup> group = [_groupManager get:groupID];
    if(group == nil || ![group.memberList containsObject:userID])
        return;
    
    [group removeMember:userID];
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if ([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
            {
               dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                   [delegate groupChanged:group withChangeType:GroupChangedTypeSomeoneQuit byOperator:userID targetUser:userID];
               });
            }
        }
    }
       
       
}
-(void)onUsersRemovedFromGroup:(NSString *)groupID operatorID:(NSString *)operatorID guestsList:(NSArray<NSString *> *)guests
{
    id<IOrayGroup> group = [_groupManager get:groupID];
    
    if(group == nil)
        return;
    
    if([guests containsObject:self.currentUser.ID])
    {
        [_groupManager remove:groupID];
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates)
            {
                if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate groupChanged:group withChangeType:GroupChangedTypeMyselfBeRemovedFromGroup byOperator:operatorID targetUser:self.currentUser.ID];
                    });
                }
            }
        }
        return;
    }
    
    for (NSString* guest in guests) {
        [group removeMember:guest];
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates)
            {
                if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate groupChanged:group withChangeType:GroupChangedTypeOtherBeRemovedFromGroup byOperator:operatorID targetUser:guest];
                    });
                }
            }
        }
    }
}
-(void)onUsersPulledIntoGroup:(NSString *)groupID operatorID:(NSString *)operationID guestsList:(NSArray<NSString *> *)guests
{
    id<IOrayGroup> group = [self getGroupByID:groupID];
    if([guests containsObject:self.currentUser.ID])
    {
        [self.currentUser joinGroup:groupID];
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates)
            {
                if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate groupChanged:group withChangeType:GroupChangedTypeMyselfBePulledIntoGroup byOperator:operationID targetUser:self.currentUser.ID];
                    });
                }
            }
        }
        
        return;
    }
    
    for (NSString* guest  in guests) {
        if(![group.memberList containsObject:guest])
        {
            [group addMember:guest];
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate groupChanged:group withChangeType:GroupChangedTypeOtherBePulledIntoGroup byOperator:operationID targetUser:guest];
                        });
                    }
                }
            }
        }
    }
}
-(void)onSomeoneJoinGroup:(NSString *)groupID userID:(NSString *)userID
{
    id<IOrayGroup> group = [_groupManager get:groupID];
    
    if(group == nil || [group.memberList containsObject:userID])
        return;
    
    [group addMember:userID];
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate groupChanged:group withChangeType:GroupChangedTypeSomeoneJoin byOperator:userID targetUser:userID];
                });
            }
        }
    }
}

-(void)onGroupDeleted:(NSObject<IOrayGroup>*)group byOperator:(NSString *)operatorID
{
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if ([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate groupChanged:group withChangeType:GroupChangedTypeGroupDeleted byOperator:operatorID targetUser:nil];
                });
            }
        }
    }
}
-(void)onGroupInfoChanged:(NSString *)groupID byOperator:(NSString *)operatorID
{
    id<IOrayGroup> group = [_groupManager get:groupID];
    if(group == nil)
        return;
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate groupChanged:group withChangeType:GroupChangedTypeInfoChanged byOperator:operatorID targetUser:nil];
                });
            }
        }
    }
}

-(void)removeGroupByID:(NSString *)groupID
{
    [self removeGroupByID:groupID operator:self.currentUser.ID];
}

-(void)removeGroupByID:(NSString *)groupId operator:(NSString*)operatorId {
    NSObject<IOrayGroup>* group = [_groupManager get:groupId];
    [_groupManager remove:groupId];
    [self.currentUser quitGroup:groupId];
    [self removeRecentItemById:groupId];

    [self onGroupDeleted:group byOperator:operatorId];
}

-(void)quitGroupById:(NSString*)groupId {
    NSObject<IOrayGroup>* group = [_groupManager get:groupId];
    [self.currentUser quitGroup:groupId];
    [self removeRecentItemById:groupId];
    [self onGroupDeleted:group byOperator:self.currentUser.ID];
}
-(NSObject<IOrayGroup>*)getGroupByID:(NSString *)groupID
{
    NSObject<IOrayGroup>* group = [_groupManager get:groupID];
    
    if(group == nil)
    {
        group = [self doGetGroupByID:groupID];
        if(groupID)
        {
            group.commentName = [self.currentUser getUnitCommentNameWithUnit:group.ID];
            [_groupManager addObject:group byKey:group.ID];
        }
    }
    
    return group;
}
-(NSArray<NSObject<IOrayGroup>*>*)getAllGroups
{
    return [_groupManager getAll];
}
-(void)onCreateGroup:(id<IOrayGroup>)group
{
    [_groupManager addObject:group byKey:group.ID];
}
-(void)removeFriend:(NSString *)friendID
{
    [self.currentUser removeFriend:friendID];
    [self onRemoveFriend:friendID];
}

-(void)onRemoveFriend:(NSString *)friendID {
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(friendRemoved:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate friendRemoved:friendID];
                });
            }
        }
    }
}
-(void)addFriend:(id<IOrayUser>)user
{
    [self.currentUser addFriendCatalog:user.ID];
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(addFriendSucceed:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate addFriendSucceed:user];
                });
            }
        }
    }
}

-(void)cancelPrepairUnit:(id<IOrayUnit>)unit
{
    if(unit.isUser)
    {
        [_userManager remove:unit.ID];
        return;
    }
    
    if(unit.unitType == OrayUnitTypeGroup)
    {
        [_groupManager remove:unit.ID];
    }
}

-(BOOL)prepairUnit:(id<IOrayUnit>)unit
{
    if(unit.unitType == OrayUnitTypeGroup)
    {
        if([_groupManager contains:unit.ID])
        {
            return NO;
        }
        
        [_groupManager addObject:unit byKey:unit.ID];
        return YES;
    }
    
    if(unit.unitType == OrayUnitTypeUser)
    {
        if([_userManager contains:unit.ID])
        {
            return NO;
        }
        
        [_userManager addObject:unit byKey:unit.ID];
        return YES;
    }
    
    return YES;
}
-(void)springUserInfoChangedEventByID:(NSString *)userID
{
    if([userID isEqualToString:self.currentUser.ID])
    {
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myBaseInfoChanged)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myBaseInfoChanged];
                    });
                }
            }
        }
        
        return;
    }
    
    id<IOrayUser> user = [self getUserByID:userID];
    
    if(user)
    {
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate userBaseInfoChanged:user];
                    });
                }
            }
        }
        
    }
}

-(BOOL)isUserInCacheUsingUserID:(NSString *)userID
{
    return [_userManager contains:userID];
}
-(void)updateUserBusinessInfoByID:(NSString *)userID info:(NSDictionary<NSString *,NSData *> *)businessInfo version:(int)latestVersion
{
    if([self.currentUser.ID isEqualToString:userID])
    {
        [self.currentUser updateBusinessInfo:businessInfo];
        self.currentUser.version = latestVersion;
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myBusinessInfoChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myBusinessInfoChanged:businessInfo];
                    });
                }
            }
        }
       
    }
    else
    {
        id<IOrayUser> user = [_userManager get:userID];
        if(user)
        {
            [user updateBusinessInfo:businessInfo];
            user.version = latestVersion;
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(userBusinessInfoChanged:changedInfo:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate userBusinessInfoChanged:user changedInfo:businessInfo];
                        });
                    }
                }
            }
            
           
        }
    }
}
-(void)updateUserBaseInfoByID:(NSString *)userID name:(NSString *)name signature:(NSString *)signature orgID:(NSString *)orgID version:(int)userLatestVersion
{
    if([self.currentUser.ID isEqualToString:userID])
    {
        self.currentUser.name = name;
        self.currentUser.signature = signature;
        self.currentUser.orgId = orgID;
        self.currentUser.version = userLatestVersion;
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myBaseInfoChanged)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myBaseInfoChanged];
                    });
                }
            }
        }
        
    }
    else
    {
        id<IOrayUser> user = [_userManager get:userID];
        if(user)
        {
            user.name = name;
            user.signature = signature;
            user.orgId = orgID;
            user.version = userLatestVersion;
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate userBaseInfoChanged:user];
                        });
                    }
                }
            }
           
        }
    }
}

-(void)updateHeadImageForUser:(NSString *)userID index:(int)defaultHeadImageIndex imageData:(NSData *)customizedHeadImage version:(int)userLatestVersion
{
    if([self.currentUser.ID isEqualToString:userID])
    {
        [self.currentUser changeHeadImageWithIndex:defaultHeadImageIndex withImage:customizedHeadImage];
        self.currentUser.version = userLatestVersion;
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myBaseInfoChanged)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myBaseInfoChanged];
                    });
                }
            }
        }
    }
    else
    {
        id<IOrayUser> user = [_userManager get:userID];
        if(user)
        {
            [user changeHeadImageWithIndex:defaultHeadImageIndex withImage:customizedHeadImage];
            user.version = userLatestVersion;
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate userBaseInfoChanged:user];
                        });
                    }
                }
            }
           
        }
    }
}

-(void)onSomeoneRegistered:(id<IOrayUser>)user
{
    [_userManager addObject:user byKey:user.ID];
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(userRegistered:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate userRegistered:user];
                });
            }
        }
    }
}

-(void)onUserDeletedWithUserID:(NSString *)userID byOperator:(NSString *)operatorID
{
    if([userID isEqualToString:self.currentUser.ID])
    {
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myselfDeleted:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myselfDeleted:operatorID];
                    });
                }
            }
        }
        
        return;
    }
    
    id<IOrayUser> user = [_userManager get:userID];
    
    if(user == nil)
        return;
    
    for (id<IOrayGroup> group  in [_groupManager getAllReadonly]) {
        if([group.memberList containsObject:userID])
        {
            [group removeMember:userID];
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate groupChanged:group withChangeType:GroupChangedTypeSomeoneDeleted byOperator:operatorID targetUser:userID];
                        });
                    }
                }
            }
            
        }
    }
    
    [_userManager remove:userID];
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(userDeleted:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate userDeleted:user];
                });
            }
        }
    }
    
}

-(void)onFriendAdded:(id<IOrayUser>)friendUser
{
    [self.currentUser addFriendCatalog:friendUser.ID];
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(friendAdded:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate friendAdded:friendUser];
                });
            }
        }
    }
   
}
-(void)changeUnitCommentNameByUnitID:(NSString *)unitID toCommentName:(NSString *)commentName
{
    id<IOrayUnit> unit = [self getUnitByID:unitID];
    
    if(unit)
    {
        unit.commentName = commentName;
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(unitCommentNameChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate unitCommentNameChanged:unit];
                    });
                }
            }
        }
        
    }
}

-(void)addFriendCatalogChanged:(NSString *)catalog;
{
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(addFriendCatalog:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate addFriendCatalog:catalog];
                });
            }
        }
    }
}

- (void)moveFriendCatalogChanged:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog
{
    [self.currentUser moveFriend:friendID fromCatalog:oldCatalog toCatalog:newCatalog];
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(moveFriendCatalog:from:to:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate moveFriendCatalog:friendID from:oldCatalog to:newCatalog];
                });
            }
        }
    }
}

-(NSObject<IOrayUnit>*)getUnitByID:(NSString *)idValue
{
    OrayUnitType type = [_unitTypeRecognizer recognizeByUnitId:idValue];
    
    if(type == OrayUnitTypeGroup)
    {
        return [self getGroupByID:idValue];
    }
    
    if(type == OrayUnitTypeUser)
    {
        return [self getUserByID:idValue];
    }
    
    return [_organizationManager getByID:idValue];
}

-(void)changeUserStatusByID:(NSString *)userID toStatus:(OrayUserStatus)status
{
    if ([userID isEqualToString:self.currentUser.ID] && self.currentUser.userStatus != status) {
        self.currentUser.userStatus = status;
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(myStatusChanged)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate myStatusChanged];
                    });
                }
            }
        }
        
        return;
    }
    
    id<IOrayUser> user = [_userManager get:userID];
    if(user != nil && user.userStatus != status)
    {
        user.userStatus = status;
        
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(userStatusChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate userStatusChanged:user];
                    });
                }
            }
        }
        
    }
}
-(NSObject<IOrayUnit>*)getUnitExistedByID:(NSString *)idValue
{
    OrayUnitType unitType = [_unitTypeRecognizer recognizeByUnitId:idValue];
    
    if(unitType == OrayUnitTypeGroup)
    {
        return [self getGroupByID:idValue];
    }
    
    if(unitType == OrayUnitTypeUser)
    {
        return [self getUserByID:idValue];
    }
    
    return [_organizationManager getByID:idValue];
}

-(NSArray<id<IOrayUser>>*)searchUserInCache:(NSString *)idOrName
{
    
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"SELF.%@ contains %@ or SELF.%@ contains %@", IOrayUnitConstants.FIELD_NAME_ID, idOrName, IOrayUnitConstants.FIELD_NAME_NAME, idOrName];
    
    return [[_userManager getAllReadonly] filteredArrayUsingPredicate:predicate];
}

-(NSArray<id<IOrayGroup>>*)searchGroupInCache:(NSString *)idOrName{
    
    
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"SELF.%K contains %@ or SELF.%K contains %@", IOrayUnitConstants.FIELD_NAME_ID, idOrName, IOrayUnitConstants.FIELD_NAME_NAME, idOrName];
    return [[_groupManager getAllReadonly]filteredArrayUsingPredicate:predicate];
}

-(void)setAllUserOffline
{
    for (id<IOrayUser> friend in [_userManager getAll]) {
        [self changeUserStatusByID:friend.ID toStatus: OrayUserStatusOffline];
    }
}

-(NSArray<id<IOrayUser>>*)getAllUser
{
    return [_userManager getAll];
}

-(void)manualSyncUserBaseInfoUsingUser:(id<IOrayUser>)userNewVersion
{
    id<IOrayUser> origin = [_userManager get:userNewVersion.ID];
    userNewVersion.commentName = [self.currentUser getUnitCommentNameWithUnit:userNewVersion.ID];
    userNewVersion.lastWordsRecord = origin.lastWordsRecord;
    [userNewVersion replaceOldUnit:origin];
    [_userManager addObject:userNewVersion byKey:userNewVersion.ID];
    
    
    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
    {
        for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
            if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [delegate userBaseInfoChanged:userNewVersion];
                });
            }
        }
    }
    
}

-(NSString *)getUserNameByID:(NSString *)userID
{
    id<IOrayUser> user = [self getUserByID:userID];
    
    if(user == nil)
    {
        return nil;
    }
    
    return user.name;
}

-(NSArray<NSString*>*)getAllUserID
{
    return [_userManager getKeyList];
}

-(void)startRefreshFriendInfo:(void(^)(void))finishBlock
{
     dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
         self->_userManager.count > 1 ? [self refreshContactRTData] : [self loadContactsFromServer];
         if(finishBlock)
         {
             finishBlock();
         }
     });
}


-(void)loadContactsFromServer
{
    
    NSMutableArray<NSString *>* allContactList = [self doGetAllContactIDs];
    
    int pageCount = (int)allContactList.count / _pageSize4LoadFriends;
    int lastPageSize = allContactList.count % _pageSize4LoadFriends;
    
    if(lastPageSize > 0)
    {
        pageCount += 1;
    }
    else
    {
        lastPageSize = _pageSize4LoadFriends;
    }
    
    if(pageCount == 1)
    {
        NSMutableArray<id<IOrayUser>>* friends = [self doGetAllContacts];
        for (id<IOrayUser> friend in friends) {
            if(![friend.ID isEqualToString:self.currentUser.ID])
            {
                friend.commentName = [self.currentUser getUnitCommentNameWithUnit:friend.ID];
                [_userManager addObject:friend byKey:friend.ID];
                if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
                {
                    for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                        if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                        {
                            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                                [delegate userBaseInfoChanged:friend];
                            });
                        }
                    }
                }
               
            }
        }
    }
    else
    {
        for(int i = 0; i < pageCount; i++)
        {
            int arrayLen = (i == pageCount -1) ? lastPageSize : _pageSize4LoadFriends;
            
            NSArray* ary = [[allContactList subarrayWithRange:NSMakeRange(i * _pageSize4LoadFriends, arrayLen)] mutableCopy];
            
            NSMutableArray<id<IOrayUser>>* friends = [self doGetSomeUsersByIDs:ary];
            
            for (id<IOrayUser> friend in friends) {
                if(![friend.ID isEqualToString:self.currentUser.ID])
                {
                    friend.commentName = [self.currentUser getUnitCommentNameWithUnit:friend.ID];
                    [_userManager addObject:friend byKey:friend.ID];
                    
                    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
                    {
                        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                            if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                            {
                                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                                    [delegate userBaseInfoChanged:friend];});
                            }
                        }
                    }
                }
            }
        }
    }
    NSMutableArray<id<IOrayGroup>> *myGroups = [self doGetMyGroups];
    for (id<IOrayGroup> group in myGroups) {
        [_groupManager addObject:group byKey:group.ID];
    }
    for (id<IOrayGroup>group in myGroups) {
        if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
        {
            for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        [delegate groupChanged:group withChangeType:GroupChangedTypeInfoChanged byOperator:nil targetUser:nil];
                    });
                }
            }
        }
    }
   

}

-(void)refreshContactRTData
{

    GGTalkContactRTData *contract = [self doGetContactsRTDatas];
    
    for (NSString* userID in [_userManager getKeyList]) {
        if ([userID isEqualToString:@""]) {
            continue;
        }
        if(![userID isEqualToString:self.currentUser.ID] &&
           ![contract.userStatusDictionary objectForKey:userID])
        {
            [_userManager remove:userID];
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(friendRemoved:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate friendRemoved:userID];});
                    }
                }
            }
            
        }
    }
    
    [contract.userStatusDictionary enumerateKeysAndObjectsUsingBlock:^(NSString * _Nonnull key, GGTalkUserRTData * _Nonnull obj, BOOL *stop){
        if([key isEqualToString:self.currentUser.ID])
        {
            return;
        }
        
        id<IOrayUser> origin = [self->_userManager get:key];
        if(origin == nil)
        {
            id<IOrayUser> user = [self doGetUserByID:key];
            user.commentName = [self.currentUser getUnitCommentNameWithUnit:user.ID];
            
            [self->_userManager addObject:user byKey:user.ID];
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate userBaseInfoChanged:user];
                        });
                    }
                }
            }
            
        }
        else
        {
            if(obj.version != origin.version)
            {
                id<IOrayUser> user = [self doGetUserByID:key];
                user.commentName = [self.currentUser getUnitCommentNameWithUnit:user.ID];
                user.lastWordsRecord = origin.lastWordsRecord;
                [user replaceOldUnit:origin];
                [self->_userManager addObject:user byKey:user.ID];
                if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
                {
                    for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                        if([delegate respondsToSelector:@selector(userBaseInfoChanged:)])
                        {
                            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                                [delegate userBaseInfoChanged:user];
                            });
                        }
                    }
                }
            }
            else
            {
                if(origin.userStatus != obj.userStatus)
                {
                    origin.userStatus = obj.userStatus;
                    if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
                    {
                        for (NSObject<BaseGlobalCacheDelegate>*delegate in self.baseGlobalCacheDelegates) {
                            if([delegate respondsToSelector:@selector(userStatusChanged:)])
                            {
                                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                                    [delegate userStatusChanged:origin];
                                });
                            }
                        }
                    }
                }
            }
        }
    }];
    
    NSMutableArray<NSString*>* updateGroupList = [NSMutableArray new];
    
    for (NSString* groupID in self.currentUser.groupList) {
        id<IOrayGroup> group = [_groupManager get:groupID];
        
        if(group == nil)
        {
            [updateGroupList addObject:groupID];
            continue;
        }
        
        if([contract.groupVersionDictionary.allKeys containsObject:groupID])
        {
            if([[contract.groupVersionDictionary objectForKey:groupID] intValue] != group.version)
            {
                [updateGroupList addObject:groupID];
                continue;
            }
        }
    }
    
    if(updateGroupList.count > 0)
    {
        NSMutableArray<id<IOrayGroup>>* newGroups = [self doGetSomeGroupsByIDs:updateGroupList];
        
        for (id<IOrayGroup> group in newGroups) {
            group.commentName = [self.currentUser getUnitCommentNameWithUnit:group.ID];
            id<IOrayGroup> old = [_groupManager get:group.ID];
            if(old != nil)
            {
                group.lastWordsRecord = old.lastWordsRecord;
                [group replaceOldUnit:old];
            }
            
            [_groupManager addObject:group byKey:group.ID];
            
            if(self.baseGlobalCacheDelegates && self.baseGlobalCacheDelegates.count > 0)
            {
                for (NSObject<BaseGlobalCacheDelegate>* delegate in self.baseGlobalCacheDelegates) {
                    if([delegate respondsToSelector:@selector(groupChanged:withChangeType:byOperator:targetUser:)])
                    {
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            [delegate groupChanged:group withChangeType:GroupChangedTypeInfoChanged byOperator:nil targetUser:nil];
                        });
                    }
                }
            }
          
        }
    }
    
}


-(id)init
{
    if(self = [super init])
    {
        _pageSize4LoadFriends = 20;
        _userManager = [[ObjectManager alloc]init];
        _groupManager = [[ObjectManager alloc]init];
        _organizationManager = nil;
        _quickAnswerList = [NSMutableArray new];
        _recentListLocker = [NSLock new];
        _countLocker = [NSLock new];
    }
    return self;
}

-(void)batchLoadCompleted
{
    [self saveUserLocalCache];
}

-(void)saveUserLocalCache
{
    [_recentListLocker lock];
    OrganizationBag<IOrayOrgItem> *bag = [[OrganizationBag<IOrayOrgItem> alloc]initWithList:[_organizationManager getItems] withVersion:_organizationManager.version];
    
    UserLocalPersistence<IOrayUser, IOrayGroup, IOrayOrgItem>* cache = [[UserLocalPersistence<IOrayUser, IOrayGroup, IOrayOrgItem> alloc]initWithUser:self.currentUser.ID friends: [_userManager getAllReadonly] withGroup:[_groupManager getAll] withRecents:_originUserLocalPersistence.recentList withQuichAnswers:_quickAnswerList withOrgBag:bag friendAddCount:_originUserLocalPersistence.friendAddCount groupRequestMsg:_originUserLocalPersistence.groupRequestMessageList];
    self->_originUserLocalPersistence = cache;
    [cache save];
    [_recentListLocker unlock];
}

-(void)initializeByCurrentUserID:(NSString *)userID unitTypeRecognizer:(id<IUnitTypeRecognizer>)reco
{
    self.baseGlobalCacheDelegates = [[NSMutableArray alloc]init];
    [self.baseGlobalCacheDelegates addObject:self];
    _unitTypeRecognizer = reco;
    _currentUser = [self doGetUserByID:userID];
    [_userManager addObject:_currentUser byKey:_currentUser.ID];
    _originUserLocalPersistence = [UserLocalPersistence loadFromLocalDbByCurrentUserID:userID];
    
    
    if(_originUserLocalPersistence == nil)
    {
        _organizationManager = [self doGetNewerOrganizationByVer:-1];
    }
    else
    {
        _quickAnswerList = _originUserLocalPersistence.quickAnswerList;
        _organizationManager = [[OrganizationManager alloc]initWithOrgList:_originUserLocalPersistence.organization.itemList withVersion:_originUserLocalPersistence.organization.version];
        OrganizationManager* tmp = [self doGetNewerOrganizationByVer:self.organizationManager.version];
        if(tmp != nil)
        {
            _organizationManager = tmp;
        }
        
        for (id<IOrayUser> user in _originUserLocalPersistence.friendList) {
            
            if(user.ID == nil)
            {
                continue;
            }
            if(user.ID != self.currentUser.ID)
            {
                user.userStatus = OrayUserStatusOffline;
                user.commentName = [self.currentUser getUnitCommentNameWithUnit:user.ID];
                [_userManager addObject:user byKey:user.ID];
            }
        }
        
        for (id<IOrayGroup> group in _originUserLocalPersistence.groupList) {
            
            group.commentName = [self.currentUser getUnitCommentNameWithUnit:group.ID];
            [_groupManager addObject:group byKey:group.ID];
        }
        
    }
}
-(id<IOrayGroup>)doGetGroupByID:(NSString *)groupID
{
    return nil;
}
-(id<IOrayUser>)getUserByID:(NSString *)userID
{
    id<IOrayUser> user = [_userManager get:userID];
    if(user == nil)
    {
        user = [self doGetUserByID:userID];
        if(user != nil)
        {
            user.commentName = [self.currentUser getUnitCommentNameWithUnit:user.ID];
            [_userManager addObject:user byKey:user.ID];
        }
    }
    
    return user;
}

-(id<IOrayUser>)doGetUserByID:(NSString*)userID
{
    return nil;
}
-(NSMutableArray<id<IOrayGroup>>*)doGetMyGroups
{
    return nil;
}
-(NSMutableArray<id<IOrayGroup>>*)doGetSomeGroupsByIDs:(NSArray<NSString*>*)groupIDList
{
    return nil;
}
-(GGTalkContactRTData *)doGetContactsRTDatas
{
    return nil;
}
-(NSMutableArray<id<IOrayUser>>*)doGetSomeUsersByIDs:(NSArray<NSString*>*)userIDList
{
    return nil;
}
-(NSMutableArray<id<IOrayUser>>*)doGetAllContacts
{
    return nil;
}
-(NSMutableArray<NSString*>*)doGetAllContactIDs
{
    return nil;
}
-(OrganizationManager<NSObject<IOrayOrgItem>*>*)doGetNewerOrganizationByVer:(int)currentOrgVersion
{
    return nil;
}
@end

//
//  UserLocalPersistence.m
//
//  Created by Ping Zhang on 17/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "UserLocalPersistence.h"


#import <ESFramework_M/ESFramework_M.h>
#import <TalkBase/TalkBase-Swift.h>
@implementation UserLocalPersistence
static NSString* const FIELDNAME_FRIENDLIST = @"firendList";
static NSString* const FIELDNAME_GROUPLIST = @"groupList";
static NSString* const FIELDNAME_ORGANIZATION = @"organization";
static NSString* const FIELDNAME_RECENTLIST = @"recentList";
static NSString* const FIELDNAME_QUICKANSWERLIST = @"quickAnswerList";
static NSString* const FIELDNAME_LOGINUSERSLIST = @"LoginUsersList";
static NSString* const FIELDNAME_FRIENDADDCOUNT = @"FriendAddCount";
static NSString* const FIELDNAME_GROUPREQUESTMESSAGELIST = @"GroupRequestMessageList";
@synthesize friendAddCount = _friendAddCount;
static LogonUsersList* _logonUserList;
static NSLock *_logonUserListLock;

-(NSUInteger)recentMessagesCount {
    NSUInteger result = 0;
    [_recentMessageCountLocker lock];
    result = _recentMessagesCount;
    [_recentMessageCountLocker unlock];
    return result;
}

-(NSMutableArray<GroupRequestContract *> *)groupRequestMessageList {
    if(!_groupRequestMessageList) {
        _groupRequestMessageList = [NSMutableArray new];
    }
    
    return _groupRequestMessageList;
}

-(void)setGroupRequestMessageList:(NSMutableArray<GroupRequestContract *> *)list {
    _groupRequestMessageList = list;
}
+(void)initialize {
    if (self == UserLocalPersistence.class) {
        _logonUserListLock = [NSLock new];
    }
}
+(LogonUsersList*)logonUserList {
    if (!_logonUserList) {
        [_logonUserListLock lock];
        if (!_logonUserList) {
            _logonUserList = [UserLocalPersistence loadLogonUserList];
            
            if(!_logonUserList) {
                _logonUserList = [[LogonUsersList alloc]init];
            }
        }
        
        _logonUserList.logonUserListChanged = ^(LogonUsersList* userList){
            [UserLocalPersistence saveLoginUserList:userList];
        };
        [_logonUserListLock unlock];
    }
    
    return _logonUserList;
}


+(LogonUsersList*)loadLogonUserList
{
    NSUserDefaults *userDefault = NSUserDefaults.standardUserDefaults;
    NSData* data = [userDefault objectForKey:FIELDNAME_LOGINUSERSLIST];
    if(data == nil) return nil;
    
    LogonUsersList* sample = [[LogonUsersList alloc]init];
    
    LogonUsersList* loginUser = (LogonUsersList*)[sample deserializeFromNSData:data];
    if(loginUser) [loginUser setAddedFlag];
    return loginUser;
}

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.friendList forKey:FIELDNAME_FRIENDLIST];
    [aCoder encodeObject:self.groupList forKey:FIELDNAME_GROUPLIST];
    [aCoder encodeObject:self.organization forKey:FIELDNAME_ORGANIZATION];
    [aCoder encodeObject:self.recentList forKey:FIELDNAME_RECENTLIST];
    [aCoder encodeObject:self.quickAnswerList forKey:FIELDNAME_QUICKANSWERLIST];
    [aCoder encodeInteger:self.friendAddCount forKey:FIELDNAME_FRIENDADDCOUNT];
    [aCoder encodeObject:self.groupRequestMessageList forKey:FIELDNAME_GROUPREQUESTMESSAGELIST];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    if(self = [super init])
    {
        self.friendList = [aDecoder decodeObjectForKey:FIELDNAME_FRIENDLIST];
        self.groupList = [aDecoder decodeObjectForKey:FIELDNAME_GROUPLIST];
        self.organization = [aDecoder decodeObjectForKey:FIELDNAME_ORGANIZATION];
        self.recentList = [aDecoder decodeObjectForKey:FIELDNAME_RECENTLIST];
        self.quickAnswerList = [aDecoder decodeObjectForKey:FIELDNAME_QUICKANSWERLIST];
        self.friendAddCount = [aDecoder decodeIntegerForKey:FIELDNAME_FRIENDADDCOUNT];
        self.groupRequestMessageList = [aDecoder decodeObjectForKey:FIELDNAME_GROUPREQUESTMESSAGELIST];
    }
    return self;
}
-(void)save
{
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *fileName = [NSString stringWithFormat:@"user%@.data", _currentUserID];
    NSString *fullFilePath = [docPath stringByAppendingPathComponent:fileName];
    
    [NSKeyedArchiver archiveRootObject:self toFile:fullFilePath];
}
+(void)saveLoginUserList:(LogonUsersList *)userList
{
    if(userList)
    {
        NSLog(@"%@", [userList getLatestLogonUser].headerImage);
        NSUserDefaults *userDefault = NSUserDefaults.standardUserDefaults;
        NSData* data = [userList serialize];
        [userDefault setObject:data forKey:FIELDNAME_LOGINUSERSLIST];
        [userDefault synchronize];
    }
}
+(id)loadFromLocalDbByCurrentUserID:(NSString *)userID
{
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *fileName = [NSString stringWithFormat:@"user%@.data", userID];
    
    NSString *fullFilePath = [docPath stringByAppendingPathComponent:fileName];
    if([NSFileManager.defaultManager fileExistsAtPath:fullFilePath])
    {
        UserLocalPersistence *localPersistence = [NSKeyedUnarchiver unarchiveObjectWithFile:fullFilePath];
        localPersistence->_currentUserID = userID;
        return localPersistence;
    }
    else
        return nil;
}

-(NSMutableArray<NSString*>*)quickAnswerList
{
    if (_quickAnswerList == nil) {
        _quickAnswerList = [[NSMutableArray alloc]init];
    }
    
    return _quickAnswerList;
}
-(void)setQuickAnswerList:(NSMutableArray<NSString *> *)quickAnswerList
{
    _quickAnswerList = quickAnswerList;
}

-(NSMutableArray<OrayRecentEntity*>*)recentList
{
    if(_recentList == nil)
    {
        _recentList = [NSMutableArray new];
    }
    
    return _recentList;
}

-(void)setRecentList:(NSMutableArray<OrayRecentEntity *> *)recentList
{
    _recentList = recentList;
}

-(OrganizationBag<id<IOrayOrgItem>> *)organization
{
    if (_organization == nil) {
        _organization = [[OrganizationBag alloc]init];
    }
    
    return _organization;
}

-(NSMutableArray<id<IOrayGroup>> *)groupList
{
    if(_groupList == nil)
    {
        _groupList = [NSMutableArray new];
    }
    
    return _groupList;
}

-(void)setGroupList:(NSMutableArray *)groupList
{
    _groupList = groupList;
}

-(NSMutableArray<id<IOrayUser>> *)friendList
{
    if(_friendList == nil)
    {
        _friendList = [NSMutableArray new];
    }
    
    return _friendList;
}

-(void)setFriendList:(NSMutableArray *)friendList
{
    _friendList = friendList;
}

-(void)setOrganization:(OrganizationBag *)organization
{
    _organization = organization;
}

-(void)increaseRecentMessageCount:(NSUInteger)count {
    [_recentMessageCountLocker lock];
    _recentMessagesCount += count;
    [_recentMessageCountLocker unlock];
}

-(void)decreaseRecentMessageCount:(NSUInteger)count {
    [_recentMessageCountLocker lock];
    _recentMessagesCount -= count;
    [_recentMessageCountLocker unlock];
}

-(id)initWithUser:(NSString*)uID friends:(NSArray *)friends withGroup:(NSArray *)groups withRecents:(NSArray<OrayRecentEntity *> *)recents withQuichAnswers:(NSArray<NSString *> *)quickAnswers withOrgBag:(OrganizationBag*)org friendAddCount:(NSUInteger)count groupRequestMsg:(NSMutableArray<GroupRequestContract *> *)groupRequestList
{
    if(self = [super init])
    {
        _currentUserID = [uID copy];
        _friendList = [NSMutableArray arrayWithArray:friends];
        _groupList = groups == nil ? [[NSMutableArray alloc]init] : [NSMutableArray arrayWithArray:groups];
        _recentList = recents == nil ? [[NSMutableArray alloc]init] : [NSMutableArray arrayWithArray:recents];
        _quickAnswerList = quickAnswers == nil ? [[NSMutableArray alloc]init] : [NSMutableArray arrayWithArray:quickAnswers];
        _friendAddCount = count;
        _groupRequestMessageList = groupRequestList;
        _organization = org;
        _recentMessageCountLocker = [NSLock new];
        _recentMessagesCount = 0;
        for (OrayRecentEntity* entity in _recentList) {
            _recentMessagesCount += entity.cachedMessageBox.count;
        }
    }
    return self;
}
@end

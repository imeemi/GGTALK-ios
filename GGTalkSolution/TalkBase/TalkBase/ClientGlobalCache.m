//
//  ClientGlobalCache.m
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "ClientGlobalCache.h"
#import <TalkBase/TalkBase-Swift.h>

@implementation ClientGlobalCache
-(id)initWithEngine:(RapidPassiveEngine *)engine withTalkHelper:(id<ITalkBaseHelper>)helper withInfoType:(TalkBaseInfoTypes *)infoTypes
{
    if(self = [super init])
    {
        _rapidEngine = engine;
        _talkBaseHelper = helper;
        _talkBaseInfoTypes = infoTypes;
        [self initializeByCurrentUserID:engine.currentUserID unitTypeRecognizer:helper];
        
    }
    
    return self;
}

-(OrganizationManager *)doGetNewerOrganizationByVer:(int)currentOrgVersion
{
    NSMutableData* data = [NSMutableData new];
    [data appendBytes:&currentOrgVersion length:sizeof(currentOrgVersion)];
    NSData* result = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getOrganization withInfo:data error:nil];
    if(result == nil)
        return nil;
    OrganizationBag* sample = [[OrganizationBag alloc]init];
    OrganizationBag *bag = (OrganizationBag*)[sample deserializeFromNSData:result];
    OrganizationManager* manager = [[OrganizationManager alloc]initWithOrgList:bag.itemList withVersion:bag.version];
    return manager;
}

-(id<IOrayGroup>)doGetGroupByID:(NSString *)groupID
{
    NSData *bGroup = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getGroup withInfo:[groupID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    GGTalkGroupEntity *sample = [[GGTalkGroupEntity alloc]init];
    return (GGTalkGroupEntity*)[sample deserializeFromNSData:bGroup];
}

-(GGTalkContactRTData *)doGetContactsRTDatas
{
    NSData *res = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getContactsRTData withInfo:nil error:nil];
    GGTalkContactRTData *sample = [[GGTalkContactRTData alloc]init];
    
    return (GGTalkContactRTData*)[sample deserializeFromNSData:res];
}

-(NSMutableArray<id<IOrayGroup>>*)doGetSomeGroupsByIDs:(NSArray<NSString*>*)groupIDList
{
    NSData* bGroup = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getSomeGroups withInfo:[self buildNSDataFromArrayOfNSString:groupIDList] error:nil];
    
    return [self buildGroupEntityListFromData:bGroup];
}

-(NSMutableArray<id<IOrayGroup>>*)buildGroupEntityListFromData:(NSData *)data
{
    NSMutableArray* sampleArray = [NSMutableArray new];
    GGTalkGroupEntity* sampleGroup = [GGTalkGroupEntity new];
    [sampleArray addObject:sampleGroup];
    
    NSMutableArray<id<IOrayGroup>>* groupList = (NSMutableArray*)[sampleArray deserializeFromNSData:data];
    
    return groupList;
}
-(NSMutableArray<id<IOrayUser>>*)buildUserEntityListFromData:(NSData *)data
{
    NSMutableArray* sampleArray = [NSMutableArray new];
    GGTalkUserEntity* sampleEntity = [GGTalkUserEntity new];
    [sampleArray addObject:sampleEntity];
    
    
    NSMutableArray<id<IOrayUser>>* userList = (NSMutableArray*)[sampleArray deserializeFromNSData:data];
    
  
    return userList;
}

-(NSData *)buildNSDataFromArrayOfNSString:(NSArray<NSString *> *)stringArray
{
    NSMutableData *data = [[NSMutableData alloc]init];
    
    int countArray = (int)stringArray.count;
    
    [data appendBytes:&countArray length:sizeof(countArray)];
    int strLen = 0;
    for (NSString* tmpString in stringArray) {
        strLen = tmpString.binaryDataLength;
        [data appendBytes:&strLen length:sizeof(int)];
        [data appendData:tmpString.binaryDataOfUTF8];
    }
    
    return data;
}

-(NSMutableArray<id<IOrayGroup>>*)doGetMyGroups
{
    NSData* bGroup = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getMyGroups withInfo:nil error:nil];
    
    return [self buildGroupEntityListFromData:bGroup];
}

-(NSMutableArray<id<IOrayUser>>*)doGetAllContacts
{
    NSData *data = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getAllContacts withInfo:nil error:nil];
    
    return [self buildUserEntityListFromData:data];
}

-(NSMutableArray<id<IOrayUser>>*)doGetSomeUsersByIDs:(NSArray<NSString*> *)userIDList
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getSomeUsers withInfo:[self buildNSDataFromArrayOfNSString:userIDList] error:nil];
    
    return [self buildUserEntityListFromData:res];
}

-(NSMutableArray<NSString*>*)doGetAllContactIDs
{
    NSData* data = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getAllContactIDs withInfo:nil error:nil];
    
    NSMutableArray* sampleArray = [[NSMutableArray alloc]init];
    [sampleArray addObject:@"sample"];
    return (NSMutableArray*)[sampleArray deserializeFromNSData:data];
}

-(id<IOrayUser>)doGetUserByID:(NSString *)userID
{
    if(userID == nil)
    {
        return [[GGTalkUserEntity alloc]init];
    }
    NSData* bUser = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseInfoTypes.getUserInfo withInfo:[userID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    
    if(bUser == nil)
    {
        return nil;
    }
    GGTalkUserEntity* sample = [[GGTalkUserEntity alloc]init];
    GGTalkUserEntity* entity = (GGTalkUserEntity*)[sample deserializeFromNSData:bUser];
    return entity;
}
@end

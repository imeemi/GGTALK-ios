//
//  OrganizationBag.m
//
//  Created by Ping Zhang on 09/02/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "OrganizationBag.h"
#import <TalkBase/TalkBase-Swift.h>
@implementation OrganizationBag
static NSString* const FIELDNAME_ITEM_LIST = @"itemList";
static NSString* const FIELDNAME_ITEM_VERSION = @"version";
@synthesize itemList = _itemList;
@synthesize version = _version;
-(id)init
{
    if(self = [super init])
    {
        NSMutableArray *ary = [NSMutableArray new];
       
        GGTalkOrganization* sample = [[GGTalkOrganization alloc]init];
        [ary addObject:sample];
        self.itemList = ary;
        self.version = 0;
    }
    
    return self;
}

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.itemList forKey:FIELDNAME_ITEM_LIST];
    [aCoder encodeObject:[NSNumber numberWithInt:self.version] forKey:FIELDNAME_ITEM_VERSION];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    if(self = [super init])
    {
        self.itemList = [aDecoder decodeObjectForKey:FIELDNAME_ITEM_LIST];
        self.version = [[aDecoder decodeObjectForKey:FIELDNAME_ITEM_VERSION] intValue];
    }
    return self;
}


-(id)initWithList:(NSArray *)list withVersion:(int)ver
{
    if(self = [super init])
    {
        self.itemList = list;
        self.version = ver;
    }
    
    return self;
}
@end

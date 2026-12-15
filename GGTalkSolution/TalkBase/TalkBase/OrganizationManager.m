//
//  OrganizationManager.m
//
//  Created by Ping Zhang on 16/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "OrganizationManager.h"
#import <TalkBase/TalkBase-Swift.h>
@implementation OrganizationManager
@synthesize version = _version;
-(id)initWithOrgList:(NSArray *)list withVersion:(int)ver
{
    if(self = [super init])
    {
        _version = ver;
        _itemManager = [[ObjectManager alloc]init];
        
        for (id<IOrayOrgItem> item in list) {
            [_itemManager addObject:item byKey:item.orgId];
        }
    }
    
    return self;
}

-(NSArray<IOrayOrgItem> *)getItems
{
    return (NSArray<IOrayOrgItem> *)[_itemManager getAllReadonly];
}

-(id)getByID:(NSString *)itemID
{
    return [_itemManager get:itemID];
}

-(void)addOrgItem:(NSObject<IOrayOrgItem> *)item
{
    if([_itemManager contains:item.orgId])
    {
        return;
    }
    
    [_itemManager addObject:item byKey:item.orgId];
    _version += 1;
    

    if(self.delegate != nil && [self.delegate respondsToSelector:@selector(orgItemAdded:)])
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self.delegate orgItemAdded:item];
        });
    }
}

-(void)updateOrgItem:(NSObject<IOrayOrgItem> *)item
{
    if(![_itemManager contains:item.orgId])
        return;
    
    [_itemManager addObject:item byKey:item.orgId];
    _version += 1;
    if(self.delegate != nil && [self.delegate respondsToSelector:@selector(orgItemChanged:)])
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self.delegate orgItemChanged:item];
        });
    }
}

-(void)deleteOrgItem:(NSString *)itemID
{
    [_itemManager remove:itemID];
    _version += 1;
    if(self.delegate != nil && [self.delegate respondsToSelector:@selector(orgItemDeleted:)])
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self.delegate orgItemDeleted:itemID];
        });
    }
}

-(NSString *)getOrgNameByID:(NSString *)orgID
{
    NSObject<IOrayOrgItem> *orgItem = [self getByID:orgID];
    
    if(orgID == nil)
    {
        return orgID;
    }
    
    return orgItem.name;
}

-(NSString *)getOrgFullNameByID:(NSString *)orgID
{
    NSObject<IOrayOrgItem> *item = [self getByID:orgID];
    
    if(item == nil)
    {
        return @"";
    }
    
    NSArray<NSString*> *idArray = [item.orgFullPath componentsSeparatedByString:FunctionOptions.orgPathSeparator];
    NSMutableArray<NSString *>* nameArray = [[NSMutableArray alloc]initWithCapacity:idArray.count];
    for(int i = 0; i < idArray.count; i++)
    {
        [nameArray addObject:[self getOrgNameByID:idArray[i]]];
    }
    NSString* contactString = [nameArray componentsJoinedByString:FunctionOptions.orgPathSeparator];
    
    return contactString;
}
@end

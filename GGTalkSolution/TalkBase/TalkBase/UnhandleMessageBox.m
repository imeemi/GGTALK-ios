//
//  UnhandleMessageBox.m
//  Created by Lawrence Zhang on 2020/11/19.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//



#import <ESFramework_M/ESFramework_M.h>
#import <TalkBase/TalkBase-Swift.h>
@implementation UnhandleMessageBox
@synthesize count;


-(void)encodeWithCoder:(NSCoder *)coder{
    
}


-(id)initWithCoder:(NSCoder *)coder{
    if(self = [super init]) {
        messageLock = [NSLock new];
    }
    
    return self;
}

@end
@implementation UnhandleFriendMessageBox
static NSString* const USER = @"user";
static NSString* const MESSAGE_LIST_FRIEND = @"messageList";
@synthesize user;


-(id)initWithCoder:(NSCoder *)coder {
    if (self = [super initWithCoder:coder]) {
        self.user = [coder decodeObjectForKey:USER];
        messageList = (NSMutableArray*)[coder decodeObjectForKey: MESSAGE_LIST_FRIEND];
    }
    return self;
}

-(void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.user forKey:USER];
    if (messageList) {
        [coder encodeObject:messageList forKey:MESSAGE_LIST_FRIEND];
    }
}

-(NSUInteger)count {
    NSUInteger result = 0;
    [messageLock lock];
    result = messageList.count;
    [messageLock unlock];
    
    return result;
}
-(id)initByUser:(NSString *)userID
{
    if(self = [super init])
    {
        self.user = userID;
        messageList = [[NSMutableArray alloc]init];
        
    }
    return self;
}

-(void)addMessageObject:(OrayParameter4*)msgObj{
    if (msgObj){
        if(messageList == nil) messageList = [NSMutableArray new];
        [messageLock lock];
        [messageList addObject:msgObj];
        [messageLock unlock];
        
        if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountIncreasedWithCountNumber:)]) {
            [self.delegate messageCountIncreasedWithCountNumber:1];
        }
    
    }
}

- (NSArray<OrayParameter4*>*)removeMessageObjectsFromList{
    NSArray<OrayParameter4*>* result = nil;
    
    [messageLock lock];
    result = [[NSArray alloc]initWithArray:messageList];
    [messageList removeAllObjects];
    [messageLock unlock];
    if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountDecreasedWithCountNumber:)]) {
        [self.delegate messageCountDecreasedWithCountNumber:result.count];
    }

    
    return result;
}

- (OrayParameter4 *)removeMessageObjectAtIndex:(NSUInteger)index {
    OrayParameter4* result = nil;
    
    [messageLock lock];
    result = [messageList objectAtIndex:index];
    [messageList removeObjectAtIndex:index];
    [messageLock unlock];
    if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountDecreasedWithCountNumber:)]) {
        [self.delegate messageCountDecreasedWithCountNumber:1];
    }
    
    return result;
}
- (NSArray *)filteredArrayUsingPredicate:(NSPredicate *)predicate{
    NSArray* result = nil;
    [messageLock lock];
    result = [messageList filteredArrayUsingPredicate:predicate];
    [messageLock unlock];
    
    return result;
}
- (OrayParameter4 *)lastMessageObject {
    OrayParameter4* result = nil;
    [messageLock lock];
    result = [messageList lastObject];
    [messageLock unlock];
    return result;
}
@end

@implementation UnhandleGroupMessageBox
static NSString* const GROUP = @"group";
static NSString* const MESSAGE_LIST_GROUP = @"messageList";
@synthesize group;

-(id)initWithCoder:(NSCoder *)coder {
    if (self = [super initWithCoder:coder]) {
        self.group = [coder decodeObjectForKey:GROUP];
        messageList = (NSMutableArray*)[coder decodeObjectForKey: MESSAGE_LIST_GROUP];
    }
    return self;
}

-(void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.group forKey:GROUP];
    if (messageList) {
        [coder encodeObject:messageList forKey:MESSAGE_LIST_GROUP];
    }
}
-(NSUInteger)count {
    NSUInteger result = 0;
    [messageLock lock];
    result = messageList.count;
    [messageLock unlock];
    
    return result;
}
-(id)initByGroup:(NSString *)groupID
{
    if(self = [super init])
    {
        group = groupID;
        messageList = [[NSMutableArray alloc]init];
    }
    return self;
}

-(void)addMessageObject:(OrayParameter3 *)msgObj {
    [messageLock lock];
    [messageList addObject:msgObj];
    [messageLock unlock];
    
    if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountIncreasedWithCountNumber:)]) {
        [self.delegate messageCountIncreasedWithCountNumber:1];
    }
}

-(NSArray<OrayParameter3*>*)removeMessageObjectsFromList {
    NSArray<OrayParameter3*>* result = nil;
    
    [messageLock lock];
    result = [[NSArray alloc]initWithArray:messageList];
    [messageList removeAllObjects];
    [messageLock unlock];
    if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountDecreasedWithCountNumber:)]) {
        [self.delegate messageCountDecreasedWithCountNumber:result.count];
    }
    return result;
}
-(OrayParameter3*)removeMessageObjectAtIndex:(NSUInteger)index{
    OrayParameter3* result = nil;
    
    [messageLock lock];
    result = [messageList objectAtIndex:index];
    [messageList removeObjectAtIndex:index];
    [messageLock unlock];

    if (self.delegate && [self.delegate respondsToSelector:@selector(messageCountDecreasedWithCountNumber:)]) {
        [self.delegate messageCountDecreasedWithCountNumber:1];
    }
    //[UnhandleMessageBox decreaseRecentMessageCount:1];
    
    return result;

}
-(OrayParameter3*)lastMessageObject{
    OrayParameter3* result = nil;
    
    [messageLock lock];
    result = [messageList lastObject];
    [messageLock unlock];
    
    return result;
}

@end

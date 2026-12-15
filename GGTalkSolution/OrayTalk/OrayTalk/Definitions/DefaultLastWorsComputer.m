//
//  DefaultLastWorsComputer.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 20/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "DefaultLastWorsComputer.h"
#import <TalkBase/TalkBase-Swift.h>
@implementation DefaultLastWorsComputer
-(id)initByResourceCenter:(ResourceCenter *)center
{
    if(self = [super init])
    {
        _resourceCenter = center;
    }
    return self;
}
-(NSString*)getLastWords:(id<IOrayTalkUnit>)unit
{
    if(!unit)
        return nil;
    if(unit.lastWordsRecord == nil || unit.lastWordsRecord.content == nil)
        return nil;
    
    return nil;
}
@end

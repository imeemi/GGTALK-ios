//
//  ClientGlobalCache.h
//  OrayTalk
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BaseGlobalCache.h"
#import <ESFramework_M/ESFramework_M.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
@class TalkBaseInfoTypes;
@protocol ITalkBaseHelper;
@interface ClientGlobalCache<__covariant TUser : NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg : NSObject<IOrayTalkOrgItem>*> : BaseGlobalCache<TUser, TGroup, TOrg>
{
    RapidPassiveEngine *_rapidEngine;
    TalkBaseInfoTypes *_talkBaseInfoTypes;
    id<ITalkBaseHelper> _talkBaseHelper;
}

-(id)initWithEngine:(RapidPassiveEngine *)engine withTalkHelper:(id<ITalkBaseHelper>)helper withInfoType:(TalkBaseInfoTypes *)infoTypes;

@end

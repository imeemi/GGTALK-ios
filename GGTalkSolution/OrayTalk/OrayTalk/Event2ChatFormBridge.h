//
//  Event2ChatFormBridge.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 13/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
#import <TalkBase/ResourceCenter.h>
#import <TalkBase/TalkBase-Swift.h>
@interface Event2ChatFormBridge<__covariant TUser : id<IOrayTalkUser>, __covariant TGroup : id<IOrayTalkGroup>, __covariant TOrg : id<IOrayTalkOrgItem>> : NSObject<BaseGlobalCacheDelegate, ContactsOutterDelegate, RapidPassiveEngineDelegate, IClientOutterDelegate, FileTransferingDelegate>
{
    ResourceCenter* _resourceCenter;
}

-(void)initWithResourceCenter:(ResourceCenter*)center;
@end

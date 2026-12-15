//
//  Event2ChatFormBridge.h

//
//  Created by Lawrence Zhang on 13/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GGTalkGUI/GGTalkGUI-Swift.h>
#import <TalkBase/ResourceCenter.h>
#import <TalkBase/TalkBase-Swift.h>
@interface Event2ChatFormBridge<__covariant TUser : id<IOrayUser>, __covariant TGroup : id<IOrayGroup>, __covariant TOrg : id<IOrayOrgItem>> : NSObject<BaseGlobalCacheDelegate, ContactsOutterDelegate, RapidPassiveEngineDelegate, IClientOutterDelegate, FileTransferingDelegate>
{
    ResourceCenter* _resourceCenter;
}

-(void)initWithResourceCenter:(ResourceCenter*)center;
@end

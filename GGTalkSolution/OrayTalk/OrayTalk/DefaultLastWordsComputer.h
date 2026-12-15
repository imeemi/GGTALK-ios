//
//  DefaultLastWordsComputer.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkBase/ResourceCenter.h>
#import <TalkBase/TalkBase-Swift.h>
@interface DefaultLastWordsComputer<__covariant TUser : NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg : NSObject<IOrayTalkOrgItem>*> : NSObject<ILastWordsComputer>
{
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
}

-(id)initByResourceCenter:(ResourceCenter<TUser, TGroup, TOrg>*)center;
@end

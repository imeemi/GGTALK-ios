//
//  DefaultLastWordsComputer.h

//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkBase/ResourceCenter.h>
#import <TalkBase/TalkBase-Swift.h>
@interface DefaultLastWordsComputer<__covariant TUser : NSObject<IOrayUser>*, __covariant TGroup : NSObject<IOrayGroup>*, __covariant TOrg : NSObject<IOrayOrgItem>*> : NSObject<ILastWordsComputer>
{
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
}

-(id)initByResourceCenter:(ResourceCenter<TUser, TGroup, TOrg>*)center;
@end

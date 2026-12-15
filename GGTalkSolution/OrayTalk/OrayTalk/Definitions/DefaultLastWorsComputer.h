//
//  DefaultLastWorsComputer.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 20/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <TalkBase/ResourceCenter.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkBase/TalkBase-Swift.h>

@interface DefaultLastWorsComputer<__covariant TUser:NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg :NSString<IOrayTalkOrgItem>* >: NSObject<ILastWordsComputer>
{
@private
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
}
-(id)initByResourceCenter:(ResourceCenter<TUser, TGroup, TOrg>*)center;
-(NSString*)getLastWords:(id<IOrayTalkUnit>)unit;
@end

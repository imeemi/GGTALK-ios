//
//  DefaultLastWorsComputer.h

//
//  Created by Lawrence Zhang on 20/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <TalkBase/ResourceCenter.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkBase/TalkBase-Swift.h>

@interface DefaultLastWorsComputer<__covariant TUser:NSObject<IOrayUser>*, __covariant TGroup : NSObject<IOrayGroup>*, __covariant TOrg :NSString<IOrayOrgItem>* >: NSObject<ILastWordsComputer>
{
@private
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
}
-(id)initByResourceCenter:(ResourceCenter<TUser, TGroup, TOrg>*)center;
-(NSString*)getLastWords:(id<IOrayUnit>)unit;
@end

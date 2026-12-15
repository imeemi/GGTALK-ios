//
//  UserInformationViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/15.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import <TalkBase/TalkBase-Swift.h>

NS_ASSUME_NONNULL_BEGIN

@interface UserInformationViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkUser> selectedUser;
@property(nonatomic)BOOL lastPageIsChatPage;
@property(nonatomic)BOOL noOperationButton;
@property(nonatomic, strong)NSDictionary* parentTitleTextDic;
-(void)removedFromFriendList;
-(void)handleOnUserBaseInfoChanged:(id<IOrayTalkUser>)user;
@end

NS_ASSUME_NONNULL_END

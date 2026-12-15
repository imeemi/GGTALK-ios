//
//  UserDetailViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/4/23.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
@protocol UserDetailViewDelegate<NSObject>
@optional
-(void)sendMessageButtonTouched:(id<IOrayTalkUnit>)unitInfo;
-(BOOL)removeUnitTouched:(id<IOrayTalkUnit>)unitInfo;
-(OrayTalkAddFriendResult)addFriendTouched:(id<IOrayTalkUnit>)friendUnit;
@end
@interface UserDetailViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkUser> unitInfo;
@property(nonatomic)BOOL readonlyFlag;
@property(nonatomic, weak)id<UserDetailViewDelegate> delegate;
@end

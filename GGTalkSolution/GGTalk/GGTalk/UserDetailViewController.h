//
//  UserDetailViewController.h

//
//  Created by Lawrence Zhang on 2018/4/23.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
@protocol UserDetailViewDelegate<NSObject>
@optional
-(void)sendMessageButtonTouched:(id<IOrayUnit>)unitInfo;
-(BOOL)removeUnitTouched:(id<IOrayUnit>)unitInfo;
-(AddFriendResult)addFriendTouched:(id<IOrayUnit>)friendUnit;
@end
@interface UserDetailViewController : GGTalkBaseViewController
@property(nonatomic, strong)id<IOrayUser> unitInfo;
@property(nonatomic)BOOL readonlyFlag;
@property(nonatomic, weak)id<UserDetailViewDelegate> delegate;
@end

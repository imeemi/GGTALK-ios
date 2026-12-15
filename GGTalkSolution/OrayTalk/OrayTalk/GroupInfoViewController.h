//
//  GroupInfoViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/7/4.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"

@protocol GroupInfoViewControllerDelegate<NSObject>
@optional
-(void)groupInfoViewControllerPopup;
@end

@interface GroupInfoViewController : OrayTalkBaseViewController<GroupInfoViewControllerDelegate, NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayTalkGroup> currentGroup;
@property(nonatomic, weak)id<GroupInfoViewControllerDelegate> delegate;
-(void)friendInfoChanged:(OrayTalkUserEntity*)user;
-(void)tableViewReloadDataWithOriginalPosition;
@end

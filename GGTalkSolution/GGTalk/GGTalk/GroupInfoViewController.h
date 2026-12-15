//
//  GroupInfoViewController.h

//
//  Created by Lawrence Zhang on 2018/7/4.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"

@protocol GroupInfoViewControllerDelegate<NSObject>
@optional
-(void)groupInfoViewControllerPopup;
@end

@interface GroupInfoViewController : GGTalkBaseViewController<GroupInfoViewControllerDelegate, NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayGroup> currentGroup;
@property(nonatomic, weak)id<GroupInfoViewControllerDelegate> delegate;
-(void)friendInfoChanged:(GGTalkUserEntity*)user;
-(void)tableViewReloadDataWithOriginalPosition;
@end

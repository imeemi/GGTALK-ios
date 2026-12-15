//
//  UpdateData4TextViewController.h
//  OrayTalk
//
//  Created by ty on 2019/10/31.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "OrayTalkBaseViewController.h"
#import <TalkBase/TalkBase-Swift.h>
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN

@interface UpdateData4TextViewController : OrayTalkBaseViewController
@property(nonatomic, strong)void(^updateDataCallback)(NSString* updatedText);
- (void)setGroupModel:(id<IOrayTalkGroup>)groupModel;
- (void)setSelectedUser:(id<IOrayTalkUser>)selectedUser;

- (void)setNavigationItemTitle:(NSString *) navigationItemTitle;
@end

NS_ASSUME_NONNULL_END

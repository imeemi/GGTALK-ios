//
//  UpdateData4TextViewController.h

//
//  Created by ty on 2019/10/31.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "GGTalkBaseViewController.h"
#import <TalkBase/TalkBase-Swift.h>
#import "GGTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN

@interface UpdateData4TextViewController : GGTalkBaseViewController
@property(nonatomic, strong)void(^updateDataCallback)(NSString* updatedText);
- (void)setGroupModel:(id<IOrayGroup>)groupModel;
- (void)setSelectedUser:(id<IOrayUser>)selectedUser;

- (void)setNavigationItemTitle:(NSString *) navigationItemTitle;
@end

NS_ASSUME_NONNULL_END

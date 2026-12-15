//
//  CreateGroupForNewDesignViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/15.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "OrayTalkBaseViewController.h"
#import <TalkBase/TalkBase-Swift.h>
NS_ASSUME_NONNULL_BEGIN
/*
@protocol GroupMemeberTableViewCellDelegate<NSObject>
-(void)selectButtonTouchedForUser:(NSString*)userId selectFlag:(BOOL)selected;
@end
@interface GroupMemeberTableViewCell: UITableViewCell
-(void)setUserById:(NSString*)userId selected:(BOOL)selectedFlag;
@property(nonatomic, weak)id<GroupMemeberTableViewCellDelegate> delegate;
@end*/

@interface CreateModifyGroupViewController : OrayTalkBaseViewController

@property(nonatomic, strong)id<IOrayTalkGroup> groupModel;
@property(nonatomic, strong)void(^doneGroupBlock)(id<IOrayTalkGroup>);
@end

NS_ASSUME_NONNULL_END

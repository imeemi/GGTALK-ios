//
//  GroupIDetailViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/16.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "OrayTalkBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
@interface GroupInfoTableViewCell : UITableViewCell
-(void)layoutWithIndex:(NSUInteger)index groupModel:(id<IOrayTalkGroup>)groupModel isPrivate:(bool) isPrivate;
@end

@protocol UserHeadCollectionViewCellDelegate<NSObject>
@optional
-(void)onModifyGroupMemberEvent;
-(void)onMemberClickEvent:(NSString *)userID;
@end

@interface UserHeadCollectionViewCell: UICollectionViewCell
@property(nonatomic)BOOL addButtonFlag;
@property(nonatomic, weak)id<UserHeadCollectionViewCellDelegate> delegate;
@property(nonatomic, strong, readonly)UIButton* headImageButton;
@property(nonatomic, strong, readonly)UILabel* userNameLabel;
-(void)setUserInfoById:(NSString*)userId;
@end

@interface GroupDetailViewController : OrayTalkBaseViewController<NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayTalkGroup> groupModel;
@end

NS_ASSUME_NONNULL_END

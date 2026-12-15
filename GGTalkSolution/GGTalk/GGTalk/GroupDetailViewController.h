//
//  GroupIDetailViewController.h

//
//  Created by Lawrence Zhang on 2019/10/16.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "GGTalkBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
@interface GroupInfoTableViewCell : UITableViewCell
-(void)layoutWithIndex:(NSUInteger)index groupModel:(id<IOrayGroup>)groupModel isPrivate:(bool) isPrivate;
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

@interface GroupDetailViewController : GGTalkBaseViewController<NoneChatViewControllerDelegate>
@property(nonatomic, strong)id<IOrayGroup> groupModel;
@end

NS_ASSUME_NONNULL_END

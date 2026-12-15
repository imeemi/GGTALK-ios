//
//  AddGroupRequestListViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/30.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@class AddGroupReqeustTableViewCell;
@protocol AddGroupReqeustTableViewCellDelegate<NSObject>
-(void)acceptButtonTouchedFromCell:(AddGroupReqeustTableViewCell*)cell;
-(void)rejectButtonTouchedFromCell:(AddGroupReqeustTableViewCell*)cell;
-(void)clickUserNameLableFromCell:(AddGroupReqeustTableViewCell*)cell;
-(void)clickGroupNameLableFromCell:(AddGroupReqeustTableViewCell*)cell;
@end
@interface AddGroupReqeustTableViewCell: UITableViewCell
@property(nonatomic, strong)AddGroupRequest* requestModel;
@property(nonatomic, weak)id<AddGroupReqeustTableViewCellDelegate> delegate;
@end
@interface AddGroupRequestListViewController : OrayTalkBaseViewController
-(void)listAddGroupRequest:(NSArray<AddGroupRequest*>*)record total:(NSUInteger)totalCount;
@end

NS_ASSUME_NONNULL_END

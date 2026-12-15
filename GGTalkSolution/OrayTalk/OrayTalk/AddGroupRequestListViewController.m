//
//  AddGroupRequestListViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/30.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "AddGroupRequestListViewController.h"
#import "UserInformationViewController.h"
#import "GroupDetailViewController.h"
@interface AddGroupReqeustTableViewCell()<UIGestureRecognizerDelegate>
{
    UIImageView* headImageView;
//    UILabel* userNameLabel;
    UILabel *userNameLable;
    UILabel* applyLabel;
    UILabel *groupNameLable;
    UILabel* commentLabel;
    UIButton *acceptButton;
    UIButton* rejectButton;
    UILabel* statusLabel;
    AddGroupRequest* _requestModel;
}
@end
@implementation AddGroupReqeustTableViewCell
-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        headImageView = [[UIImageView alloc]init];
        userNameLable = [[UILabel alloc]init];
        userNameLable.textColor = UIColor.blueColor;
        applyLabel = [[UILabel alloc] init];
        applyLabel.textColor = UIColor.blackColor;
        applyLabel.text = @"申请加入";
        groupNameLable = [[UILabel alloc] init];
        groupNameLable.textColor = UIColor.blueColor;
        commentLabel = [[UILabel alloc]init];
        acceptButton = [UIButton buttonWithType:UIButtonTypeCustom];
        rejectButton = [UIButton buttonWithType:UIButtonTypeCustom];
        statusLabel = [[UILabel alloc]init];
        [acceptButton setTitle:@"同意" forState:UIControlStateNormal];
        acceptButton.layer.cornerRadius = 5;
        acceptButton.backgroundColor = UIColor.greenColor;
        
        [rejectButton setTitle:@"拒绝" forState:UIControlStateNormal];
        rejectButton.layer.cornerRadius = 5;
        rejectButton.backgroundColor = UIColor.redColor;
        
        statusLabel.font = [UIFont systemFontOfSize:15];
        statusLabel.textColor = UIColor.lightGrayColor;
        
        commentLabel.font = [UIFont systemFontOfSize:13];
        commentLabel.textColor = UIColor.lightGrayColor;
        [self.contentView addSubview:headImageView];
        [self.contentView addSubview:userNameLable];
        [self.contentView addSubview:applyLabel];
        [self.contentView addSubview:groupNameLable];
        [self.contentView addSubview:commentLabel];
        [self.contentView addSubview:acceptButton];
        [self.contentView addSubview:rejectButton];
        [self.contentView addSubview:statusLabel];
        
        [acceptButton addTarget:self action:@selector(acceptButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        [rejectButton addTarget:self action:@selector(rejectButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        
        userNameLable.userInteractionEnabled = YES;
        [userNameLable addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickUserNameLable:)]];
        groupNameLable.userInteractionEnabled = YES;
        [groupNameLable addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickGroupNameLable:)]];
    }
    return self;
}

-(void)clickUserNameLable:(UITapGestureRecognizer *)gestureRecognizer
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(clickUserNameLableFromCell:)])
    {
        [self.delegate clickUserNameLableFromCell:self];
    }
}

-(void)clickGroupNameLable:(UITapGestureRecognizer *)gestureRecognizer
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(clickGroupNameLableFromCell:)])
    {
        [self.delegate clickGroupNameLableFromCell:self];
    }
}

-(void)acceptButtonTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(acceptButtonTouchedFromCell:)])
    {
        [self.delegate acceptButtonTouchedFromCell:self];
    }
}

-(void)rejectButtonTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(rejectButtonTouchedFromCell:)])
    {
        [self.delegate rejectButtonTouchedFromCell:self];
    }

}

-(void)setRequestModel:(AddGroupRequest *)model;
{
    _requestModel = model;
    id<IOrayTalkUser> requestUser = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:model.requesterId];
    id<IOrayTalkGroup> group = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:model.groupId];
    
    [headImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(5);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.width.height.mas_equalTo(50);
    }];
    headImageView.image = [UIImage imageNamed:@"Group1"];
    headImageView.layer.cornerRadius = 25;
    headImageView.layer.masksToBounds = YES;
    
    groupNameLable.text = group.name;
    if([requestUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        userNameLable.text = @"我";
    }
    else
    {
        NSString *name = requestUser.displayName;
        if([name isEqualToString:@""])
        {
            name = requestUser.name;
        }
        userNameLable.text = name;
    }
    UIFont *font=[UIFont systemFontOfSize:12];
    userNameLable.font =font;
    //CGSize lblSize = [userNameLable.text boundingRectWithSize:CGSizeMake(MAXFLOAT, 30) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:font} context:nil].size;
    userNameLable.numberOfLines = 0;
    userNameLable.lineBreakMode = NSLineBreakByTruncatingMiddle;
    /*
    [userNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headImageView.mas_right).mas_offset(5);
        maker.top.mas_equalTo(headImageView.mas_top);
        maker.height.mas_equalTo(12);
        maker.width.mas_equalTo(lblSize.width * 1.1);
    }];*/
    applyLabel.font = font;
    /*
    [applyLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(userNameLable.mas_right);
        maker.top.mas_equalTo(userNameLable.mas_top);
        maker.height.mas_equalTo(userNameLable.mas_height);
        maker.width.mas_equalTo(65);
    }];*/
    groupNameLable.font = font;
    groupNameLable.numberOfLines = 0;
    groupNameLable.lineBreakMode = NSLineBreakByTruncatingMiddle;
    /*
    [groupNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.left.mas_equalTo(applyLabel.mas_right);
                maker.top.mas_equalTo(applyLabel.mas_top);
                maker.height.mas_equalTo(userNameLable.mas_height);
            }];*/
    if(model.comment == nil || [model.comment isEqualToString:@""]) commentLabel.text = @"无";
    else commentLabel.text = model.comment;
    /*
    [commentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
       maker.left.mas_equalTo(userNameLable.mas_left);
       maker.bottom.mas_equalTo(headImageView.mas_bottom);
       maker.height.mas_equalTo(13);
    }];*/
    if(model.state == 0)
    {
        if([requestUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
        {
            statusLabel.hidden = NO;
            acceptButton.hidden = YES;
            rejectButton.hidden = YES;
            statusLabel.text = @"已发送";
            [statusLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(self.contentView).mas_offset(-10);
                maker.centerY.mas_equalTo(self.contentView);
                maker.height.mas_equalTo(15);
                maker.width.mas_equalTo(60);
            }];
            [userNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.left.mas_equalTo(headImageView.mas_right).mas_offset(5);
                maker.top.mas_equalTo(headImageView.mas_top);
                maker.height.mas_equalTo(12);
                maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
            }];
            
            [applyLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.left.mas_equalTo(userNameLable.mas_left);
                maker.top.mas_equalTo(userNameLable.mas_bottom).mas_offset(5);
                maker.height.mas_equalTo(userNameLable.mas_height);
                maker.width.mas_equalTo(50);
            }];
            
            [groupNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                        maker.left.mas_equalTo(applyLabel.mas_right).mas_offset(5);
                        maker.top.mas_equalTo(applyLabel.mas_top);
                        maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
                maker.height.mas_equalTo(userNameLable.mas_height);
                    }];
            
            [commentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
               maker.left.mas_equalTo(userNameLable.mas_left);
               maker.bottom.mas_equalTo(headImageView.mas_bottom);
               maker.height.mas_equalTo(13);
                maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
            }];
            
            
        }
        else
        {
            statusLabel.hidden = YES;
            acceptButton.hidden = NO;
            rejectButton.hidden = NO;
            
            [acceptButton mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(self.contentView.mas_right).mas_offset(-5);
                maker.centerY.mas_equalTo(self.contentView.mas_centerY);
                maker.height.mas_equalTo(30);
                maker.width.mas_equalTo(60);
            }];
            
            [rejectButton mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(acceptButton.mas_left).mas_offset(-5);
                maker.centerY.mas_equalTo(self.contentView.mas_centerY);
                maker.height.mas_equalTo(30);
                maker.width.mas_equalTo(60);
            }];
            
            [userNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.left.mas_equalTo(headImageView.mas_right).mas_offset(5);
                maker.top.mas_equalTo(headImageView.mas_top);
                maker.height.mas_equalTo(12);
                maker.right.mas_equalTo(rejectButton.mas_left).mas_offset(-5);
            }];
            
            [applyLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.left.mas_equalTo(userNameLable.mas_left);
                maker.top.mas_equalTo(userNameLable.mas_bottom).mas_offset(5);
                maker.height.mas_equalTo(userNameLable.mas_height);
                maker.width.mas_equalTo(50);
            }];
            
            [groupNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                        maker.left.mas_equalTo(applyLabel.mas_right).mas_offset(5);
                        maker.top.mas_equalTo(applyLabel.mas_top);
                        maker.right.mas_equalTo(rejectButton.mas_left).mas_offset(-5);
                        maker.height.mas_equalTo(userNameLable.mas_height);
                    }];
            
            [commentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
               maker.left.mas_equalTo(userNameLable.mas_left);
               maker.bottom.mas_equalTo(headImageView.mas_bottom);
               maker.height.mas_equalTo(13);
                maker.right.mas_equalTo(rejectButton.mas_left).mas_offset(-5);
            }];
            
            
            
        }
    }
    else
    {
        acceptButton.hidden = YES;
        rejectButton.hidden = YES;
        statusLabel.hidden = NO;
        if(model.state == 1)
        {
            statusLabel.text = @"已接受";
        }
        else
        {
            statusLabel.text = @"已拒绝";
        }
        [statusLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.right.mas_equalTo(self.contentView).mas_offset(-10);
            maker.centerY.mas_equalTo(self.contentView);
            maker.height.mas_equalTo(15);
            maker.width.mas_equalTo(60);
        }];
        [userNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(headImageView.mas_right).mas_offset(5);
            maker.top.mas_equalTo(headImageView.mas_top);
            maker.height.mas_equalTo(12);
            maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
        }];
        
        [applyLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(userNameLable.mas_left);
            maker.top.mas_equalTo(userNameLable.mas_bottom).mas_offset(5);
            maker.height.mas_equalTo(userNameLable.mas_height);
            maker.width.mas_equalTo(50);
        }];
        
        [groupNameLable mas_remakeConstraints:^(MASConstraintMaker* maker){
                    maker.left.mas_equalTo(applyLabel.mas_right).mas_offset(5);
                    maker.top.mas_equalTo(applyLabel.mas_top);
                    maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
            maker.height.mas_equalTo(userNameLable.mas_height);
                }];
        
        [commentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
           maker.left.mas_equalTo(userNameLable.mas_left);
           maker.bottom.mas_equalTo(headImageView.mas_bottom);
           maker.height.mas_equalTo(13);
            maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
        }];
    }
}

-(AddGroupRequest*)requestModel
{
    return _requestModel;
}
@end

@interface AddGroupRequestListViewController ()<UITableViewDelegate, UITableViewDataSource, AddGroupReqeustTableViewCellDelegate, BaseGlobalCacheDelegate>
{
    UITableView* tableView;
    NSArray<AddGroupRequest*>* requestRecords;
}
@end

@implementation AddGroupRequestListViewController

- (void)orayTalkViewDidLoad {
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getAddGroupPage];
    self.title = @"群消息";
    tableView = [[UITableView alloc]init];
    tableView.delegate = self;
    tableView.dataSource = self;
    [self.view addSubview:tableView];
    tableView.allowsSelection = NO;
    tableView.tableFooterView = [[UIView alloc]init];
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.left.bottom.right.mas_equalTo(self.view);
    }];
    
}

-(void)listAddGroupRequest:(NSArray<AddGroupRequest *> *)record total:(NSUInteger)totalCount
{
    requestRecords = record;
    [tableView reloadData];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(requestRecords) return requestRecords.count;
    else return 0;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 70;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* addGroupRequestCellIdentifier = @"addGroupRequestCellIdentifier";
    AddGroupReqeustTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:addGroupRequestCellIdentifier];
    if(!cell)
    {
        cell = [[AddGroupReqeustTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:addGroupRequestCellIdentifier];
    }
    
    cell.requestModel = [requestRecords objectAtIndex:indexPath.row];
    cell.delegate = self;
    return cell;
}

-(void)clickUserNameLableFromCell:(AddGroupReqeustTableViewCell*)cell
{
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddGroupRequest* request = [requestRecords objectAtIndex:indexPath.row];
    UserInformationViewController* vc = [[UserInformationViewController alloc]init];
    vc.noOperationButton = YES;
     id<IOrayTalkUser> requestUser = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:request.requesterId];
    vc.selectedUser = requestUser;
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)clickGroupNameLableFromCell:(AddGroupReqeustTableViewCell*)cell
{
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddGroupRequest* request = [requestRecords objectAtIndex:indexPath.row];
    id<IOrayTalkGroup> group = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:request.groupId];
    GroupDetailViewController *vc = [[GroupDetailViewController alloc]init];
    vc.groupModel = group;
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)acceptButtonTouchedFromCell:(AddGroupReqeustTableViewCell *)cell
{
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddGroupRequest* request = [requestRecords objectAtIndex:indexPath.row];
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter handleAddGroupRequestFromRequesterId:request.requesterId group:request.groupId agreeFlag:YES];
    request.state = 1;
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
}

-(void)rejectButtonTouchedFromCell:(AddGroupReqeustTableViewCell *)cell
{
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddGroupRequest* request = [requestRecords objectAtIndex:indexPath.row];
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter handleAddGroupRequestFromRequesterId:request.requesterId group:request.groupId agreeFlag:NO];
    request.state = 2;
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];

}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
#pragma mark 实现BaseGlobalCacheDelegate
-(void)unitCommentNameChanged:(id<IOrayTalkUnit>)unit;{
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [tableView reloadData];
    }];
}

-(void)groupChanged:(id<IOrayTalkGroup>)group withChangeType:(OrayTalkGroupChangedType)type byOperator:(NSString *)operatorID targetUser:(NSString *)targetUserID
{
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [tableView reloadData];
    }];
}

@end

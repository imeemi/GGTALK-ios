//
//  GroupMembersForAtViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/30.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "GroupMembersForAtViewController.h"
@interface GroupMembersForAtTableViewCell()
{
    UIImageView* headImageView;
    UILabel* userNameLabel;
    UIButton* selectButton;
    id model;
    BOOL selectedStatus;
}
@end
@implementation GroupMembersForAtTableViewCell
-(id)dataModel
{
    return model;
}
-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        headImageView = [[UIImageView alloc]init];
        userNameLabel = [[UILabel alloc]init];
        selectButton = [UIButton buttonWithType:UIButtonTypeCustom];
        userNameLabel.font = [UIFont systemFontOfSize:12];
        [self.contentView addSubview:headImageView];
        [self.contentView addSubview:userNameLabel];
        [self.contentView addSubview:selectButton];
        
        [selectButton addTarget:self action:@selector(selectButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}

-(void)selectButtonTouched:(id)sender
{
    selectedStatus = !selectedStatus;
    if(selectedStatus)
    {
        [selectButton setBackgroundImage:[UIImage imageNamed:@"checkbox_checked"] forState:UIControlStateNormal];
    }
    else
    {
        [selectButton setBackgroundImage:[UIImage imageNamed:@"checkbox_unchecked"] forState:UIControlStateNormal];
    }
    if(self.delegate && [self.delegate respondsToSelector:@selector(selectButtonTouchedToSelectionStatus:tableViewCell:)])
    {
        [self.delegate selectButtonTouchedToSelectionStatus:selectedStatus tableViewCell:self];
    }
}

-(void)setModel:(id)value selectedStatus:(BOOL)status
{
    model = value;
    selectedStatus = status;
    if(status)
    {
        [selectButton setBackgroundImage:[UIImage imageNamed:@"checkbox_checked"] forState:UIControlStateNormal];
    }
    else
    {
        [selectButton setBackgroundImage:[UIImage imageNamed:@"checkbox_unchecked"] forState:UIControlStateNormal];
    }
    
    [selectButton mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(self.contentView.mas_right).mas_offset(-10);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.height.width.mas_equalTo(20);
    }];
    
    if ([value isKindOfClass:[NSString class]]) {
        headImageView.hidden = YES;
        userNameLabel.text = value;
        [userNameLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(45);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.right.mas_equalTo(selectButton.mas_left).mas_offset(-5);
            maker.height.mas_equalTo(12);
        }];
    }
    else
    {
        id<IOrayTalkUser> user = value;
        headImageView.hidden = NO;
        headImageView.image = [GlobalResourceManager getHeadImageByUser:user];
        [headImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(10);
            maker.height.width.mas_equalTo(30);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        }];
        headImageView.layer.cornerRadius = 15;
        headImageView.layer.masksToBounds = YES;
        
        userNameLabel.text = user.name;
        [userNameLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(headImageView.mas_right).mas_offset(5);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.right.mas_equalTo(selectButton.mas_left).mas_offset(-5);
            maker.height.mas_equalTo(12);
        }];
    }
}

@end
@interface GroupMembersForAtViewController ()<UITableViewDelegate, UITableViewDataSource, GroupMembersForAtTableViewCellDelegate>
{
    UILabel* displayLabel;
    UITableView* tableView;
    NSMutableArray<NSString*>* allMemberList;
    NSMutableArray<NSString*>* selectedAtMembersList;
}
@end

@implementation GroupMembersForAtViewController

- (void)orayTalkViewDidLoad {
    self.title = @"选择提醒的人";
    selectedAtMembersList = [NSMutableArray new];
    UIView *displayView = [[UIView alloc]init];
    [self.view addSubview:displayView];
    [displayView mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(65);
        }
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(50);
    }];
    
    displayLabel = [[UILabel alloc]init];
    displayLabel.font = [UIFont systemFontOfSize:15];
    [displayView addSubview:displayLabel];
    displayLabel.text = @"已选择";
    [displayLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayView.mas_left).mas_offset(10);
        maker.centerY.mas_equalTo(displayView.mas_centerY);
        maker.height.mas_equalTo(20);
        maker.right.mas_equalTo(displayView.mas_right).mas_offset(-10);
    }];
    
    tableView = [[UITableView alloc]init];
    tableView.allowsSelection = NO;
    [self.view addSubview:tableView];
    tableView.dataSource = self;
    tableView.delegate = self;
    
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(displayView.mas_bottom);
        maker.left.right.bottom.mas_equalTo(self.view);
    }];
    
    allMemberList = [NSMutableArray new];
    [allMemberList addObjectsFromArray: [_currentGroup memberList]];
 
    UIBarButtonItem *rightButton = [[UIBarButtonItem alloc] initWithTitle:@"确定"
                                                                    style:UIBarButtonItemStyleDone target:self action:@selector(confirmAtMembersButtonTouched:)];
    self.navigationItem.rightBarButtonItem = rightButton;
}
-(void)confirmAtMembersButtonTouched:(id)sender
{
    if(self.atMemberSelectedBlock)
    {
        self.atMemberSelectedBlock(selectedAtMembersList);
    }
    [self.navigationController popViewControllerAnimated:YES];
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(allMemberList && allMemberList.count > 0)
    {
        return allMemberList.count + 1;
    }
    else
    {
        return 0;
    }
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 40;
}
-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* groupMembersForAtTableViewCellIdentifier = @"groupMembersForAtTableViewCellIdentifier";
    GroupMembersForAtTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:groupMembersForAtTableViewCellIdentifier];
    if(!cell)
    {
        cell = [[GroupMembersForAtTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:groupMembersForAtTableViewCellIdentifier];
        
    }
    cell.delegate = self;
    if(indexPath.row == 0)
    {
        if(selectedAtMembersList.count == allMemberList.count)
        {
            [cell setModel:@"全体成员" selectedStatus:YES];
        }
        else
        {
            [cell setModel:@"全体成员" selectedStatus:NO];
        }
    }
    else
    {
        id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:[allMemberList objectAtIndex:indexPath.row - 1]];
        if([selectedAtMembersList containsObject:user.ID])
        {
            [cell setModel:user selectedStatus:YES];
        }
        else
        {
            [cell setModel:user selectedStatus:NO];
        }
    }
    
    return cell;
}

-(void)selectButtonTouchedToSelectionStatus:(BOOL)targetSelectionStatus tableViewCell:(GroupMembersForAtTableViewCell *)cell
{
    NSIndexPath* indexPath = [tableView indexPathForCell:cell];
    if(indexPath.row == 0 && [cell.dataModel isKindOfClass:[NSString class]])
    {
        if(targetSelectionStatus)
        {
            [selectedAtMembersList removeAllObjects];
            [selectedAtMembersList addObjectsFromArray:allMemberList];
        }
        else
        {
            [selectedAtMembersList removeAllObjects];
        }
    }
    else
    {
        id<IOrayTalkUser> user = cell.dataModel;
        if(targetSelectionStatus)
        {
            [selectedAtMembersList addObject:user.ID];
        }
        else
        {
            [selectedAtMembersList removeObject:user.ID];
        }
    }
    
    [tableView reloadData];
}
@end
